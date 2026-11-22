// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../generated/protocol.dart';
import '../orders/order_events.dart';
import 'points_calculator.dart';
import 'reward_ledger.dart';
import 'rewards_push.dart';
import 'vip_status.dart';

/// Lo que las recompensas hacen con los pedidos (ver [OrderEvents]): al
/// entregarse, acreditan los puntos de compra; la cotización los estima; al
/// cancelarse, devuelven el vale que usó.
class RewardsOrderEvents implements OrderEvents {
  RewardsOrderEvents({
    required this._ledger,
    required this._vips,
    required this._push,
  });

  final RewardLedger _ledger;
  final VipStatus _vips;
  final RewardsPush _push;

  /// Las reglas que pueden dar puntos de compra.
  static const _purchaseTypes = {
    RewardRuleType.purchase,
    RewardRuleType.productBonus,
    RewardRuleType.categoryBonus,
    RewardRuleType.campaign,
  };

  @override
  Future<int> estimatePoints(
    Session session, {
    required UuidValue? customerId,
    required List<PointsLine> lines,
    required int totalCents,
    required DateTime placedAt,
  }) async {
    if (customerId == null) return 0;
    final settings = await _ledger.settings(session);
    if (!settings.enabled) return 0;
    return _points(
      session,
      settings,
      customerId: customerId,
      lines: lines,
      totalCents: totalCents,
      at: placedAt,
    );
  }

  @override
  Future<int> delivered(
    Session session,
    Order order,
    List<PointsLine> lines,
    Transaction transaction,
  ) async {
    final settings = await _ledger.settings(session, transaction: transaction);
    if (!settings.enabled) return 0;
    final points = await _points(
      session,
      settings,
      customerId: order.customerId,
      lines: lines,
      // Sin el envío: no da puntos.
      totalCents: order.totalCents - order.deliveryFeeCents,
      at: order.createdAt,
      transaction: transaction,
    );
    final earned = points <= 0
        ? 0
        : await _ledger.credit(
            session,
            userId: order.customerId,
            points: points,
            kind: RewardEntryKind.earned,
            idempotencyKey: 'order:${order.id}',
            orderId: order.id,
            transaction: transaction,
          );
    // El primer pedido entregado: su hito y, si alguien lo invitó, el
    // referido. Los dos se dan una sola vez (por su clave).
    if (await _isFirstDelivered(session, order, transaction)) {
      await _ledger.grantMilestone(
        session,
        order.customerId,
        RewardMilestone.firstOrder,
        transaction,
      );
      await _ledger.grantReferral(session, order.customerId, transaction);
    }
    // En el pedido van solo los de compra: los hitos están en el historial.
    return earned;
  }

  /// Si [order] es el primer pedido entregado de su cliente (ya está
  /// guardado como entregado en esta transacción).
  Future<bool> _isFirstDelivered(
    Session session,
    Order order,
    Transaction transaction,
  ) async =>
      await Order.db.count(
        session,
        where: (other) =>
            other.customerId.equals(order.customerId) &
            other.status.equals(OrderStatus.delivered) &
            other.id.notEquals(order.id),
        transaction: transaction,
      ) ==
      0;

  /// El vale que usó [order] vuelve a estar disponible. Si para entonces ya
  /// venció, se devuelven sus puntos (`refunded`) y queda anulado.
  @override
  Future<void> cancelled(
    Session session,
    Order order,
    Transaction transaction,
  ) async {
    final voucher = await RewardVoucher.db.findFirstRow(
      session,
      where: (voucher) =>
          voucher.orderId.equals(order.id) &
          voucher.status.equals(RewardVoucherStatus.used),
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    if (voucher == null) return;
    if (_ledger.now().isBefore(voucher.expiresAt)) {
      await RewardVoucher.db.updateRow(
        session,
        voucher.copyWith(
          status: RewardVoucherStatus.available,
          orderId: null,
          usedAt: null,
        ),
        transaction: transaction,
      );
      return;
    }
    await RewardVoucher.db.updateRow(
      session,
      voucher.copyWith(
        status: RewardVoucherStatus.cancelled,
        cancelReason:
            'Se canceló el pedido N.º ${order.number} y el vale ya había '
            'vencido',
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
      reason: 'Por tu vale vencido: ${voucher.name}',
      transaction: transaction,
    );
  }

  @override
  void announce(Order order) => _push.announce(order);

  Future<int> _points(
    Session session,
    RewardSettings settings, {
    required UuidValue customerId,
    required List<PointsLine> lines,
    required int totalCents,
    required DateTime at,
    Transaction? transaction,
  }) async {
    final rules = await RewardRule.db.find(
      session,
      where: (rule) =>
          rule.active.equals(true) & rule.type.inSet(_purchaseTypes),
      transaction: transaction,
    );
    if (rules.isEmpty) return 0;
    final customer = await User.db.findById(
      session,
      customerId,
      transaction: transaction,
    );
    final isVip =
        settings.vipMultiplierPercent != 100 &&
        customer != null &&
        await _vips.isActiveVip(session, customer.email);
    return pointsForOrder(
      rules: rules,
      lines: lines,
      totalCents: totalCents,
      at: at,
      vipMultiplierPercent: settings.vipMultiplierPercent,
      isVip: isVip,
    );
  }
}
