// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/money.dart';
import '../generated/protocol.dart';
import '../promotions/promotion_engine.dart';
import 'voucher_benefits.dart';

/// Un vale aplicado a un carrito: lo que descuenta y, si regala un
/// producto, su línea de regalo (a S/ 0).
typedef AppliedVoucher = ({
  VoucherOffer offer,
  int discountCents,
  PricedLine? giftLine,
});

/// Lo que descuenta [voucher] sobre [linesTotalCents], la suma de las
/// líneas después de las promociones:
///
/// - un descuento fijo: el monto, sin pasar del total;
/// - un porcentaje: hacia abajo, con su tope;
/// - bajo la compra mínima, o un vale que no descuenta (producto gratis,
///   premio en tienda): 0.
int voucherDiscountCents(VoucherOffer voucher, int linesTotalCents) {
  if (linesTotalCents <= 0 ||
      linesTotalCents < (voucher.minPurchaseCents ?? 0)) {
    return 0;
  }
  switch (voucher.type) {
    case RewardItemType.discountFixed:
      final amount = voucher.amountCents ?? 0;
      return amount < linesTotalCents ? amount : linesTotalCents;
    case RewardItemType.discountPercent:
      final discount = linesTotalCents * (voucher.percent ?? 0) ~/ 100;
      final max = voucher.maxDiscountCents;
      return max != null && discount > max ? max : discount;
    case RewardItemType.freeProduct:
    case RewardItemType.inStorePrize:
      return 0;
  }
}

/// [voucher] aplicado a [cart] o, si no sirve, por qué (para el cliente):
///
/// - un descuento bajo la compra mínima ("Compra mínima S/ 50");
/// - un producto gratis que no existe, está de baja o no alcanza: su stock
///   cuenta lo que ya lleva el carrito (comprado o de regalo). [products]
///   tiene que traer ese producto si existe;
/// - un premio en tienda, que no va en pedidos.
(AppliedVoucher?, String?) applyVoucher(
  VoucherOffer voucher,
  PricedCart cart,
  Map<UuidValue, Product> products,
) {
  switch (voucher.type) {
    case RewardItemType.discountFixed:
    case RewardItemType.discountPercent:
      final min = voucher.minPurchaseCents;
      if (min != null && cart.totalCents < min) {
        return (null, 'Compra mínima ${_soles(min)}');
      }
      return (
        (
          offer: voucher,
          discountCents: voucherDiscountCents(voucher, cart.totalCents),
          giftLine: null,
        ),
        null,
      );
    case RewardItemType.freeProduct:
      final product = products[voucher.productId];
      if (product == null || !product.active) {
        return (
          null,
          'El producto de tu vale ya no está disponible: el vale sigue '
              'disponible',
        );
      }
      final quantity = voucher.quantity ?? 1;
      final inCart = cart.lines
          .where((line) => line.productId == product.id)
          .fold(0, (sum, line) => sum + line.quantity);
      if (product.currentStock < inCart + quantity) {
        return (
          null,
          '${product.name} no tiene stock: tu vale sigue disponible',
        );
      }
      return (
        (
          offer: voucher,
          discountCents: 0,
          giftLine: PricedLine(
            productId: product.id!,
            name: product.name,
            quantity: quantity,
            listUnitPriceCents: product.priceCents,
            unitPriceCents: 0,
            lineTotalCents: 0,
            isGift: true,
            promotions: const [],
          ),
        ),
        null,
      );
    case RewardItemType.inStorePrize:
      return (null, 'Este premio se entrega en la tienda: muestra tu código');
  }
}

/// "S/ 50" si son soles enteros; si no, "S/ 17.90".
String _soles(int cents) =>
    cents % 100 == 0 ? 'S/ ${cents ~/ 100}' : formatSoles(cents);
