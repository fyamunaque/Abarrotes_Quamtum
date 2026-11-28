import 'package:serverpod/serverpod.dart';

import '../common/http_json.dart';
import '../generated/protocol.dart' hide AuditLogRepository;
import '../staff/audit_log_repository.dart';
import 'reward_ledger.dart';
import 'reward_redemptions.dart';

/// Los vales desde el panel: buscarlos por código, entregar los premios en
/// tienda y anularlos (los puntos vuelven).
class RewardVouchersAdmin {
  RewardVouchersAdmin({required this._ledger, required this._audit});

  final RewardLedger _ledger;
  final AuditLogRepository _audit;

  static final _withUser = RewardVoucher.include(user: User.include());

  /// El vale con [code], normalizado como el de recojo (mayúsculas y sin
  /// espacios), con su cliente; 404 si no existe. Si venció, ya se ve
  /// vencido.
  Future<RewardVoucher> byCode(Session session, String code) async {
    final normalized = code.replaceAll(RegExp(r'\s'), '').toUpperCase();
    final found = await RewardVoucher.db.findFirstRow(
      session,
      where: (voucher) => voucher.code.equals(normalized),
    );
    if (found == null) throw const ApiException(404, 'Vale no encontrado');
    await expireVouchers(session, _ledger.now(), userId: found.userId);
    return (await RewardVoucher.db.findById(
      session,
      found.id!,
      include: _withUser,
    ))!;
  }

  /// Entrega el premio en tienda del vale [id]: lo deja usado, con quién y
  /// cuándo, y queda en la bitácora. Solo un premio en tienda disponible.
  Future<RewardVoucher> deliver(Session session, User by, UuidValue id) async {
    await session.db.transaction((transaction) async {
      final voucher = await _locked(session, id, transaction);
      if (voucher.type != RewardItemType.inStorePrize) {
        throw const ApiException.badRequest(
          'Este vale se usa en un pedido: no se entrega en la tienda',
        );
      }
      final now = _ledger.now();
      _assertAvailable(voucher, now);
      final customer = await User.db.findById(
        session,
        voucher.userId,
        transaction: transaction,
      );
      await RewardVoucher.db.updateRow(
        session,
        voucher.copyWith(
          status: RewardVoucherStatus.used,
          usedAt: now,
          deliveredByEmail: by.email,
        ),
        transaction: transaction,
      );
      await _audit.record(
        session,
        action: AuditAction.rewardVoucherDelivered,
        actorUserId: by.id,
        targetEmail: customer?.email,
        details: {'voucher': voucher.code, 'item': voucher.name},
        transaction: transaction,
      );
    });
    return _withCustomer(session, id);
  }

  /// Anula el vale [id] con [reason]: queda anulado, sus puntos vuelven
  /// (`refunded`, con quién lo hizo) y queda en la bitácora. Solo uno
  /// disponible: uno usado ya se gastó y uno vencido no devuelve puntos.
  Future<RewardVoucher> cancel(
    Session session,
    User by,
    UuidValue id, {
    required String reason,
  }) async {
    await session.db.transaction((transaction) async {
      // El vale y después la cuenta (credit), como al cancelar un pedido.
      final voucher = await _locked(session, id, transaction);
      if (voucher.status != RewardVoucherStatus.available) {
        throw const ApiException.conflict('Solo se anula un vale disponible');
      }
      _assertAvailable(voucher, _ledger.now());
      await RewardVoucher.db.updateRow(
        session,
        voucher.copyWith(
          status: RewardVoucherStatus.cancelled,
          cancelReason: reason,
        ),
        transaction: transaction,
      );
      await _ledger.credit(
        session,
        userId: voucher.userId,
        points: voucher.pointsSpent,
        kind: RewardEntryKind.refunded,
        idempotencyKey: 'voucher-refund:${voucher.id}',
        voucherId: voucher.id,
        staffEmail: by.email,
        reason: reason,
        transaction: transaction,
      );
      final customer = await User.db.findById(
        session,
        voucher.userId,
        transaction: transaction,
      );
      await _audit.record(
        session,
        action: AuditAction.rewardVoucherCancelled,
        actorUserId: by.id,
        targetEmail: customer?.email,
        details: {
          'voucher': voucher.code,
          'item': voucher.name,
          'points': voucher.pointsSpent,
          'reason': reason,
        },
        transaction: transaction,
      );
    });
    return _withCustomer(session, id);
  }

  /// Los últimos 20 vales de [userId], los disponibles primero.
  Future<List<RewardVoucher>> ofCustomer(
    Session session,
    UuidValue userId,
  ) async {
    await expireVouchers(session, _ledger.now(), userId: userId);
    return availableFirst(
      await RewardVoucher.db.find(
        session,
        where: (voucher) => voucher.userId.equals(userId),
        orderByList: (voucher) => [
          voucher.createdAt.desc(),
          voucher.id.desc(),
        ],
        limit: 20,
      ),
    );
  }

  Future<RewardVoucher> _locked(
    Session session,
    UuidValue id,
    Transaction transaction,
  ) async =>
      await RewardVoucher.db.findById(
        session,
        id,
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      ) ??
      (throw const ApiException(404, 'Vale no encontrado'));

  void _assertAvailable(RewardVoucher voucher, DateTime now) {
    final problem = switch (voucher.status) {
      RewardVoucherStatus.used => 'Este vale ya se usó',
      RewardVoucherStatus.cancelled => 'Este vale fue anulado',
      RewardVoucherStatus.expired => 'Este vale venció',
      RewardVoucherStatus.available when !now.isBefore(voucher.expiresAt) =>
        'Este vale venció',
      RewardVoucherStatus.available => null,
    };
    if (problem != null) throw ApiException.conflict(problem);
  }

  Future<RewardVoucher> _withCustomer(Session session, UuidValue id) async =>
      (await RewardVoucher.db.findById(session, id, include: _withUser))!;
}
