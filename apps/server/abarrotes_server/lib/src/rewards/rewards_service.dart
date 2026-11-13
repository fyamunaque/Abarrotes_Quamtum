// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../common/pagination.dart';
import '../generated/protocol.dart';
import 'reward_ledger.dart';
import 'rewards_account_events.dart';
import 'vip_status.dart';

/// Lo que ve un cliente de sus recompensas: la configuración, su cuenta,
/// cuándo vence su saldo, si todavía puede elegir quién lo invitó y si es
/// VIP (para el multiplicador).
typedef RewardsMe = ({
  RewardSettings settings,
  RewardAccount account,
  DateTime? expiresAt,
  bool canSetReferrer,
  bool isVip,
});

/// Un movimiento del historial, con el número del pedido si vino de uno.
typedef RewardEntryRow = ({RewardPointEntry entry, int? orderNumber});

/// Las recompensas de cada cliente: su saldo, su historial y quién lo invitó.
class RewardsService {
  RewardsService({required this._ledger, required this._vips});

  final RewardLedger _ledger;
  final VipStatus _vips;

  /// Las recompensas de [user]. Si ya tiene celular y DNI, le da el hito de
  /// cuenta completa (las cuentas completas antes del módulo lo reciben aquí).
  Future<RewardsMe> me(Session session, User user) async {
    final settings = await _ledger.settings(session);
    if (settings.enabled && isProfileComplete(user)) {
      await session.db.transaction(
        (transaction) => _ledger.grantMilestone(
          session,
          user.id!,
          RewardMilestone.profileComplete,
          transaction,
        ),
      );
    }
    final account = await session.db.transaction(
      (transaction) =>
          _ledger.account(session, user.id!, transaction: transaction),
    );
    return _view(session, user, settings, account);
  }

  /// Los movimientos de [user], el más nuevo primero, de a [page].
  Future<(List<RewardEntryRow>, int)> entries(
    Session session,
    User user,
    PageQuery page,
  ) async {
    Expression where(RewardPointEntryTable entry) =>
        entry.userId.equals(user.id);
    final rows = await RewardPointEntry.db.find(
      session,
      where: where,
      orderByList: (entry) => [entry.createdAt.desc(), entry.id.desc()],
      limit: page.limit,
      offset: page.offset,
    );
    final total = await RewardPointEntry.db.count(session, where: where);
    final orderIds = {for (final row in rows) ?row.orderId};
    final numbers = {
      if (orderIds.isNotEmpty)
        for (final order in await Order.db.find(
          session,
          where: (order) => order.id.inSet(orderIds),
        ))
          order.id!: order.number,
    };
    return (
      [for (final row in rows) (entry: row, orderNumber: numbers[row.orderId])],
      total,
    );
  }

  /// Guarda que a [user] lo invitó el dueño de [code]: una sola vez, antes
  /// de su primer pedido, sin su propio código y sin invitarse mutuamente.
  Future<RewardsMe> setReferrer(
    Session session,
    User user,
    String code,
  ) async {
    final settings = await _ledger.settings(session);
    if (!settings.enabled) {
      throw const ApiException.conflict('Las recompensas no están disponibles');
    }
    final normalized = code.replaceAll(RegExp(r'\s'), '').toUpperCase();
    final account = await session.db.transaction((transaction) async {
      final mine = await _ledger.account(
        session,
        user.id!,
        transaction: transaction,
        lock: true,
      );
      final inviter = await RewardAccount.db.findFirstRow(
        session,
        where: (account) => account.referralCode.equals(normalized),
        transaction: transaction,
      );
      if (inviter == null) {
        throw const ApiException.badRequest('Ese código no existe');
      }
      if (inviter.userId == user.id) {
        throw const ApiException.badRequest('No puedes usar tu propio código');
      }
      if (mine.referredByUserId != null) {
        throw const ApiException.conflict('Ya tienes quien te invitó');
      }
      if (await _hasOrders(session, user, transaction)) {
        throw const ApiException.conflict(
          'El código solo se puede usar antes de tu primer pedido',
        );
      }
      // Acreditar el referido bloquea las dos cuentas: con un referido mutuo,
      // dos entregas a la vez podrían trabarse.
      if (inviter.referredByUserId == user.id) {
        throw const ApiException.badRequest(
          'No pueden invitarse el uno al otro',
        );
      }
      return RewardAccount.db.updateRow(
        session,
        mine.copyWith(referredByUserId: inviter.userId),
        transaction: transaction,
      );
    });
    return _view(session, user, settings, account);
  }

  Future<RewardsMe> _view(
    Session session,
    User user,
    RewardSettings settings,
    RewardAccount account,
  ) async => (
    settings: settings,
    account: account,
    expiresAt: _ledger.expiresAt(account, settings),
    canSetReferrer:
        account.referredByUserId == null && !await _hasOrders(session, user),
    isVip:
        settings.vipMultiplierPercent != 100 &&
        await _vips.isActiveVip(session, user.email),
  );

  Future<bool> _hasOrders(
    Session session,
    User user, [
    Transaction? transaction,
  ]) async =>
      await Order.db.count(
        session,
        where: (order) => order.customerId.equals(user.id),
        transaction: transaction,
      ) >
      0;
}
