import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/voucher_benefits.dart';
import 'package:abarrotes_server/src/orders/voucher_discount.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

VoucherOffer _offer(
  RewardItemType type, {
  int? amountCents,
  int? percent,
  int? maxDiscountCents,
  int? minPurchaseCents,
}) => (
  id: const Uuid().v7obj(),
  name: 'Vale',
  type: type,
  amountCents: amountCents,
  percent: percent,
  maxDiscountCents: maxDiscountCents,
  minPurchaseCents: minPurchaseCents,
  productId: null,
  quantity: null,
  expiresAt: DateTime.utc(2026, 12, 1),
);

void main() {
  test('el fijo mayor que el total descuenta solo el total', () {
    final fixed = _offer(RewardItemType.discountFixed, amountCents: 1000);

    expect(voucherDiscountCents(fixed, 600), 600);
    expect(voucherDiscountCents(fixed, 2450), 1000);
  });

  test('el porcentaje, con su tope', () {
    final tenPercent = _offer(
      RewardItemType.discountPercent,
      percent: 10,
      maxDiscountCents: 500,
    );

    expect(voucherDiscountCents(tenPercent, 3000), 300);
    expect(voucherDiscountCents(tenPercent, 10000), 500);
  });

  test('bajo la compra mínima da 0', () {
    final fixed = _offer(
      RewardItemType.discountFixed,
      amountCents: 1000,
      minPurchaseCents: 5000,
    );

    expect(voucherDiscountCents(fixed, 4999), 0);
    expect(voucherDiscountCents(fixed, 5000), 1000);
  });

  test('el porcentaje redondea hacia abajo', () {
    final fifteen = _offer(RewardItemType.discountPercent, percent: 15);

    // 999 × 15 % = 149.85
    expect(voucherDiscountCents(fifteen, 999), 149);
  });

  test('un producto gratis o un premio en tienda no descuenta', () {
    expect(voucherDiscountCents(_offer(RewardItemType.freeProduct), 5000), 0);
    expect(voucherDiscountCents(_offer(RewardItemType.inStorePrize), 5000), 0);
  });
}
