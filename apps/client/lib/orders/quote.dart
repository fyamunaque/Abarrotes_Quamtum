import '../common/money.dart';
import 'order.dart';

/// Cómo se cobraría el carrito hoy (`POST /orders/quote` en apps/server),
/// sin guardar nada: cada línea con sus promociones, los regalos en sus
/// propias líneas (en 0), el subtotal, los descuentos, el total y los avisos
/// ("Solo quedaba 1 de Sal 1 kg para regalo"). Con cuenta, también los vales
/// de recompensas que sirven para el carrito y el que se aplicó.
class Quote {
  const Quote({
    required this.lines,
    required this.subtotalCents,
    required this.discountCents,
    required this.totalCents,
    this.notices = const [],
    this.requested = const [],
    this.owner,
    this.pointsEstimate = 0,
    this.vouchers = const [],
    this.voucher,
    this.delivery,
    this.addressId,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory Quote.fromJson(Object? json) => switch (json) {
    {
          'lines': final List<Object?> lines,
          'subtotal': final String subtotal,
          'discount': final String discount,
          'total': final String total,
        } &&
        final Map<Object?, Object?> map =>
      Quote(
        lines: [for (final line in lines) OrderLine.fromJson(line)],
        subtotalCents: parseCents(subtotal),
        discountCents: parseCents(discount),
        totalCents: parseCents(total),
        notices: switch (map['notices']) {
          final List<Object?> notices => [
            for (final notice in notices)
              if (notice is String) notice,
          ],
          _ => const [],
        },
        pointsEstimate: map['pointsEstimate'] as int? ?? 0,
        vouchers: switch (map['vouchers']) {
          final List<Object?> vouchers => [
            for (final voucher in vouchers) VoucherOffer.fromJson(voucher),
          ],
          _ => const [],
        },
        voucher: switch (map['voucher']) {
          {
            'id': final String id,
            'name': final String name,
            'discount': final String discount,
          } =>
            (id: id, name: name, discountCents: parseCents(discount)),
          _ => null,
        },
        delivery: switch (map['delivery']) {
          final Map<Object?, Object?> delivery => (
            estimateCents: _cents(delivery['estimate']),
            distanceKm: (delivery['distanceKm'] as num?)?.toDouble(),
            outsideZone: delivery['outsideZone'] == true,
          ),
          _ => null,
        },
      ),
    _ => throw FormatException('No es una cotización', json),
  };

  final List<OrderLine> lines;
  final int subtotalCents;

  /// Lo que ahorran las promociones y el vale ([voucher]) juntos.
  final int discountCents;
  final int totalCents;
  final List<String> notices;

  /// Lo que se pidió cotizar (productos y cantidades). El servidor deja
  /// afuera los que ya no están (con su aviso): por esto se sabe si es la
  /// del carrito.
  final List<({String productId, int quantity})> requested;

  /// Para quién se pidió: el correo de la cuenta, o null sin cuenta. Con
  /// otra cuenta, otras promociones.
  final String? owner;

  /// Los puntos de recompensas que daría el pedido al recibirlo (0 sin
  /// cuenta o con las recompensas apagadas).
  final int pointsEstimate;

  /// Los vales de la cuenta que sirven para este carrito.
  final List<VoucherOffer> vouchers;

  /// El vale aplicado: su nombre y lo que descuenta (0 si regala un
  /// producto, que va en las líneas con [OrderLine.fromReward]).
  final AppliedVoucher? voucher;

  /// El envío a la dirección cotizada: el estimado (null si no se sabe:
  /// sin la ubicación de la tienda o de la dirección, o sin tarifa), a
  /// cuántos km y si queda fuera de la zona habitual.
  final QuoteDelivery? delivery;

  /// A qué dirección guardada se cotizó el envío (null: la principal del
  /// servidor). Si el carrito ya va a otra, [delivery] no es el suyo.
  final String? addressId;

  /// Lo que descuenta el vale (va incluido en [discountCents]).
  int get voucherDiscountCents => voucher?.discountCents ?? 0;

  /// Lo que ahorran solo las promociones.
  int get promotionDiscountCents => discountCents - voucherDiscountCents;

  /// La misma, con lo que se pidió, para quién y a qué dirección.
  Quote forRequest(
    List<({String productId, int quantity})> lines, {
    String? owner,
    String? addressId,
  }) => Quote(
    lines: this.lines,
    subtotalCents: subtotalCents,
    discountCents: discountCents,
    totalCents: totalCents,
    notices: notices,
    requested: lines,
    owner: owner,
    pointsEstimate: pointsEstimate,
    vouchers: vouchers,
    voucher: voucher,
    delivery: delivery,
    addressId: addressId,
  );

  /// La línea de [productId] que se compra (no un regalo), si está.
  OrderLine? lineOf(String productId) => lines
      .where((line) => !line.isGift && line.productId == productId)
      .firstOrNull;

  /// Los regalos (de las promociones y del vale).
  List<OrderLine> get gifts => [
    for (final line in lines)
      if (line.isGift) line,
  ];
}

/// El vale aplicado a una cotización.
typedef AppliedVoucher = ({String id, String name, int discountCents});

/// El envío de una cotización (`delivery` de `POST /orders/quote`).
typedef QuoteDelivery = ({
  int? estimateCents,
  double? distanceKm,
  bool outsideZone,
});

/// Un vale de recompensas que sirve para el carrito (en la cotización):
/// lo que descuenta o el producto que regala, y cuándo vence.
class VoucherOffer {
  const VoucherOffer({
    required this.id,
    required this.name,
    required this.type,
    required this.expiresAt,
    this.amountCents,
    this.percent,
    this.maxDiscountCents,
    this.minPurchaseCents,
    this.productId,
    this.quantity,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory VoucherOffer.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'name': final String name,
          'type': final String type,
          'expiresAt': final String expiresAt,
        } &&
        final Map<Object?, Object?> map =>
      VoucherOffer(
        id: id,
        name: name,
        type: type,
        expiresAt: DateTime.parse(expiresAt),
        amountCents: _cents(map['amount']),
        percent: map['percent'] as int?,
        maxDiscountCents: _cents(map['maxDiscount']),
        minPurchaseCents: _cents(map['minPurchase']),
        productId: map['productId'] as String?,
        quantity: map['quantity'] as int?,
      ),
    _ => throw FormatException('No es un vale', json),
  };

  final String id;
  final String name;

  /// Como en el servidor: `discountFixed`, `discountPercent` o
  /// `freeProduct`.
  final String type;
  final DateTime expiresAt;
  final int? amountCents;
  final int? percent;
  final int? maxDiscountCents;
  final int? minPurchaseCents;
  final String? productId;
  final int? quantity;
}

int? _cents(Object? amount) => amount is String ? parseCents(amount) : null;
