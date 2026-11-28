// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../generated/protocol.dart';
import 'referral_code.dart';
import 'reward_ledger.dart';
import 'vip_status.dart';

/// Un premio del catálogo como lo ve un cliente: cuántos puntos le faltan,
/// si se agotó y si lo puede canjear ahora.
typedef CatalogItem = ({
  RewardItem item,
  int missingPoints,
  bool soldOut,
  bool available,
});

/// Si [item] se puede canjear en [at]: encendido y dentro de sus fechas, que
/// son días de la tienda: [inicio 00:00, día siguiente al fin 00:00).
bool itemOnSale(RewardItem item, DateTime at) =>
    item.active &&
    (item.startDate == null || !at.isBefore(item.startDate!)) &&
    (item.endDate == null || at.isBefore(item.endDate!));

/// Pasa a `expired` los vales disponibles cuyo `expiresAt` ya pasó en [now]
/// (de [userId], o de todos). Es un solo UPDATE condicionado: si otra
/// transacción usó o anuló el vale antes, ese queda como lo dejó.
Future<void> expireVouchers(
  Session session,
  DateTime now, {
  UuidValue? userId,
  Transaction? transaction,
}) => RewardVoucher.db.updateWhere(
  session,
  columnValues: (voucher) => [voucher.status(RewardVoucherStatus.expired)],
  where: (voucher) =>
      (userId == null ? Constant.bool(true) : voucher.userId.equals(userId)) &
      voucher.status.equals(RewardVoucherStatus.available) &
      (voucher.expiresAt <= now),
  transaction: transaction,
  noReturn: true,
);

/// Si un vale cuenta para el límite por cliente de su premio: los vivos, es
/// decir, los usados y los disponibles que todavía no vencieron en [now]
/// (aunque no se hayan marcado). Los vencidos y los anulados, no.
Expression countsForLimit(RewardVoucherTable voucher, DateTime now) =>
    voucher.status.equals(RewardVoucherStatus.used) |
    (voucher.status.equals(RewardVoucherStatus.available) &
        (voucher.expiresAt > now));

/// [vouchers] (el más nuevo primero) con los disponibles adelante, el que
/// vence antes primero.
List<RewardVoucher> availableFirst(List<RewardVoucher> vouchers) {
  final available = [
    for (final voucher in vouchers)
      if (voucher.status == RewardVoucherStatus.available) voucher,
  ]..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
  return [
    ...available,
    for (final voucher in vouchers)
      if (voucher.status != RewardVoucherStatus.available) voucher,
  ];
}

/// El catálogo de premios, los canjes y los vales de cada cliente.
///
/// Canjear bloquea la cuenta y después el premio, siempre en ese orden: dos
/// canjes del mismo cliente no gastan dos veces los mismos puntos, dos
/// clientes no se llevan el último premio y nadie se traba.
class RewardRedemptions {
  RewardRedemptions({
    required this._ledger,
    required this._vips,
    String Function()? newCode,
  }) : _newCode = newCode ?? randomRewardCode;

  final RewardLedger _ledger;
  final VipStatus _vips;
  final String Function() _newCode;

  /// Cuántas veces se prueba otro código si el elegido ya existe.
  static const _codeAttempts = 10;

  /// Los premios que se pueden canjear hoy, el más barato primero, con lo
  /// que le falta a [user] para cada uno. Con el módulo apagado, ninguno.
  Future<List<CatalogItem>> catalog(Session session, User user) async {
    final settings = await _ledger.settings(session);
    if (!settings.enabled) return const [];
    final now = _ledger.now();
    final account = await session.db.transaction(
      (transaction) =>
          _ledger.account(session, user.id!, transaction: transaction),
    );
    final items = [
      for (final item in await RewardItem.db.find(
        session,
        where: (item) => item.active.equals(true),
        orderByList: (item) => [item.pointsCost.asc(), item.name.asc()],
      ))
        if (itemOnSale(item, now)) item,
    ];
    final isVip =
        items.any((item) => item.vipOnly) &&
        await _vips.isActiveVip(session, user.email);
    final limited = {
      for (final item in items)
        if (item.perCustomerLimit != null) item.id!,
    };
    final counts = <UuidValue, int>{};
    if (limited.isNotEmpty) {
      for (final voucher in await RewardVoucher.db.find(
        session,
        where: (voucher) =>
            voucher.userId.equals(user.id) &
            voucher.itemId.inSet(limited) &
            countsForLimit(voucher, now),
      )) {
        counts.update(voucher.itemId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (final item in items)
        _catalogItem(
          item,
          balance: account.balance,
          isVip: isVip,
          redeemed: counts[item.id] ?? 0,
        ),
    ];
  }

  CatalogItem _catalogItem(
    RewardItem item, {
    required int balance,
    required bool isVip,
    required int redeemed,
  }) {
    final missing = item.pointsCost > balance ? item.pointsCost - balance : 0;
    final soldOut = item.stock != null && item.stock! <= 0;
    final limit = item.perCustomerLimit;
    return (
      item: item,
      missingPoints: missing,
      soldOut: soldOut,
      available:
          missing == 0 &&
          !soldOut &&
          (limit == null || redeemed < limit) &&
          (!item.vipOnly || isVip),
    );
  }

  /// Canjea el premio [itemId] para [user]: descuenta los puntos (un
  /// movimiento `redeemed` con el vale), baja el stock y devuelve el vale.
  Future<RewardVoucher> redeem(
    Session session,
    User user,
    UuidValue itemId,
  ) async {
    final isVip = await _vips.isActiveVip(session, user.email);
    // Un rechazo se devuelve en lugar de lanzarse, para que la transacción
    // se confirme: así queda el vencimiento que haya aplicado la cuenta (un
    // saldo vencido no vuelve) y nada más, porque los chequeos van antes de
    // escribir.
    final result = await session.db.transaction<Object>((transaction) async {
      final settings = await _ledger.settings(
        session,
        transaction: transaction,
      );
      if (!settings.enabled) {
        return const ApiException.conflict(
          'Las recompensas no están disponibles',
        );
      }
      final account = await _ledger.account(
        session,
        user.id!,
        transaction: transaction,
        lock: true,
      );
      final item = await RewardItem.db.findById(
        session,
        itemId,
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      if (item == null) return const ApiException(404, 'El premio no existe');
      final now = _ledger.now();
      if (!itemOnSale(item, now)) {
        return const ApiException.badRequest('Este premio no está disponible');
      }
      if (item.vipOnly && !isVip) {
        return const ApiException.forbidden(
          'Este premio es solo para clientes VIP',
        );
      }
      if (item.stock != null && item.stock! <= 0) {
        return const ApiException.conflict('Este premio se agotó');
      }
      final limit = item.perCustomerLimit;
      if (limit != null &&
          await RewardVoucher.db.count(
                session,
                where: (voucher) =>
                    voucher.userId.equals(user.id) &
                    voucher.itemId.equals(item.id) &
                    countsForLimit(voucher, now),
                transaction: transaction,
              ) >=
              limit) {
        return const ApiException.conflict(
          'Ya canjeaste este premio el máximo de veces',
        );
      }
      if (account.balance < item.pointsCost) {
        return ApiException.conflict(
          'No te alcanzan los puntos: te faltan '
          '${item.pointsCost - account.balance}',
        );
      }
      final voucher = await _createVoucher(
        session,
        user,
        item,
        now,
        transaction,
      );
      await _ledger.credit(
        session,
        userId: user.id!,
        points: -item.pointsCost,
        kind: RewardEntryKind.redeemed,
        voucherId: voucher.id,
        transaction: transaction,
      );
      if (item.stock != null) {
        await RewardItem.db.updateRow(
          session,
          item.copyWith(stock: item.stock! - 1),
          transaction: transaction,
        );
      }
      return voucher;
    });
    if (result is ApiException) throw result;
    return result as RewardVoucher;
  }

  /// Los vales de [user]: los disponibles primero (el que vence antes,
  /// arriba) y después los demás, el más nuevo primero. Con [status], solo
  /// los de ese estado. Los que vencieron sin usarse se marcan antes.
  Future<List<RewardVoucher>> vouchers(
    Session session,
    User user, {
    RewardVoucherStatus? status,
  }) async {
    await expireVouchers(session, _ledger.now(), userId: user.id!);
    return availableFirst(
      await RewardVoucher.db.find(
        session,
        where: (voucher) =>
            voucher.userId.equals(user.id) &
            (status == null
                ? Constant.bool(true)
                : voucher.status.equals(status)),
        orderByList: (voucher) => [
          voucher.createdAt.desc(),
          voucher.id.desc(),
        ],
      ),
    );
  }

  /// El vale de [item] para [user], con una copia del premio y su vigencia.
  /// Lo crea dentro de un savepoint: si el código salió repetido, se deshace
  /// solo ese intento y se prueba con otro.
  Future<RewardVoucher> _createVoucher(
    Session session,
    User user,
    RewardItem item,
    DateTime now,
    Transaction transaction,
  ) async {
    for (var attempt = 0; attempt < _codeAttempts; attempt++) {
      final savepoint = await transaction.createSavepoint();
      try {
        final voucher = await RewardVoucher.db.insertRow(
          session,
          RewardVoucher(
            code: _newCode(),
            userId: user.id!,
            itemId: item.id!,
            name: item.name,
            type: item.type,
            amountCents: item.amountCents,
            percent: item.percent,
            maxDiscountCents: item.maxDiscountCents,
            minPurchaseCents: item.minPurchaseCents,
            productId: item.productId,
            quantity: item.quantity,
            pointsSpent: item.pointsCost,
            createdAt: now,
            expiresAt: now.add(Duration(days: item.voucherValidityDays)),
          ),
          transaction: transaction,
        );
        await savepoint.release();
        return voucher;
      } on DatabaseUniqueViolationException {
        await savepoint.rollback();
      }
    }
    throw StateError('No se pudo crear un código de vale');
  }
}
