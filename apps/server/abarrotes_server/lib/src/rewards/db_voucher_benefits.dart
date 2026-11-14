// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../generated/protocol.dart';
import '../orders/voucher_benefits.dart';
import 'reward_ledger.dart';

/// Los vales en los pedidos (ver [VoucherBenefits]), con la hora del libro.
/// No miran si el módulo está encendido: un vale ya dado sirve hasta vencer.
class DbVoucherBenefits implements VoucherBenefits {
  DbVoucherBenefits({required this._ledger});

  final RewardLedger _ledger;

  @override
  Future<List<VoucherOffer>> availableFor(
    Session session,
    UuidValue customerId, {
    Transaction? transaction,
  }) async => [
    for (final voucher in await RewardVoucher.db.find(
      session,
      where: (voucher) =>
          voucher.userId.equals(customerId) &
          voucher.status.equals(RewardVoucherStatus.available) &
          (voucher.expiresAt > _ledger.now()) &
          voucher.type.notEquals(RewardItemType.inStorePrize),
      orderByList: (voucher) => [voucher.expiresAt.asc(), voucher.id.asc()],
      transaction: transaction,
    ))
      voucherOffer(voucher),
  ];

  @override
  Future<VoucherOffer> use(
    Session session,
    UuidValue voucherId, {
    required UuidValue customerId,
    required UuidValue orderId,
    required Transaction transaction,
  }) async {
    final voucher = await RewardVoucher.db.findById(
      session,
      voucherId,
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    if (voucher == null) {
      throw const ApiException.badRequest('Ese vale no existe');
    }
    if (voucher.userId != customerId) {
      throw const ApiException.badRequest('Este vale no es de tu cuenta');
    }
    final now = _ledger.now();
    final problem = switch (voucher.status) {
      RewardVoucherStatus.used => 'Este vale ya se usó',
      RewardVoucherStatus.cancelled => 'Este vale fue anulado',
      RewardVoucherStatus.expired => 'Este vale venció',
      RewardVoucherStatus.available when !now.isBefore(voucher.expiresAt) =>
        'Este vale venció',
      RewardVoucherStatus.available
          when voucher.type == RewardItemType.inStorePrize =>
        'Este premio se entrega en la tienda: muestra tu código',
      RewardVoucherStatus.available => null,
    };
    if (problem != null) throw ApiException.badRequest(problem);
    await RewardVoucher.db.updateRow(
      session,
      voucher.copyWith(
        status: RewardVoucherStatus.used,
        orderId: orderId,
        usedAt: now,
      ),
      transaction: transaction,
    );
    return voucherOffer(voucher);
  }
}

/// [voucher] como lo ven los pedidos.
VoucherOffer voucherOffer(RewardVoucher voucher) => (
  id: voucher.id!,
  name: voucher.name,
  type: voucher.type,
  amountCents: voucher.amountCents,
  percent: voucher.percent,
  maxDiscountCents: voucher.maxDiscountCents,
  minPurchaseCents: voucher.minPurchaseCents,
  productId: voucher.productId,
  quantity: voucher.quantity,
  expiresAt: voucher.expiresAt,
);
