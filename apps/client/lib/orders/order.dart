import '../common/money.dart';
import 'fulfillment.dart';
import 'order_status.dart';

/// Un pedido de la cuenta, como lo manda el servidor (`orderJson` en
/// apps/server). Montos en céntimos.
class Order {
  const Order({
    required this.id,
    required this.status,
    required this.totalCents,
    this._subtotalCents,
    this.discountCents = 0,
    required this.createdAt,
    required this.lines,
    this.number,
    this.fulfillmentType = FulfillmentType.delivery,
    this.deliveryAddress,
    this.deliveryAddressLabel,
    this.deliveryDetails,
    this.deliveryReference,
    this.deliveryLocation,
    this.pickupCode,
    this.deliveryCode,
    this.hasDeliveryCode = false,
    this.deliveredWithoutCodeReason,
    this.pointsEarned,
    this.rewardDiscountCents = 0,
    this.rewardVoucherName,
    this.readyForPickupAt,
    this.allowedNextStatuses = const [],
    this.priceChanges = const [],
    this.notices = const [],
    this.deliveryFeeStatus = DeliveryFeeStatus.notNeeded,
    this.deliveryFeeCents = 0,
    this.deliveryFeeEstimateCents,
    this.deliveryFeeOffers = const [],
    this.counterOffersLeft = 0,
    this.cancelReason,
    this.deliveryDistanceKm,
  });

  /// Lanza [FormatException] si [json] no tiene la forma de un pedido.
  factory Order.fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'status': final String status,
      'total': final String total,
      'createdAt': final String createdAt,
      'items': final List<Object?> items,
    }) {
      final statuses = OrderStatus.values.asNameMap();
      return Order(
        id: id,
        number: json['number'] as int?,
        status:
            statuses[status] ??
            (throw FormatException('Estado desconocido', status)),
        // Sin el campo (un servidor anterior), a domicilio.
        fulfillmentType: switch (json['fulfillmentType']) {
          final String type =>
            FulfillmentType.values.asNameMap()[type] ??
                (throw FormatException('Tipo de entrega desconocido', type)),
          _ => FulfillmentType.delivery,
        },
        totalCents: parseCents(total),
        // Sin los campos (un servidor anterior), sin descuentos.
        subtotalCents: switch (json['subtotal']) {
          final String subtotal => parseCents(subtotal),
          _ => null,
        },
        discountCents: switch (json['discount']) {
          final String discount => parseCents(discount),
          _ => 0,
        },
        deliveryAddress: json['deliveryAddress'] as String?,
        deliveryAddressLabel: json['deliveryAddressLabel'] as String?,
        deliveryDetails: json['deliveryDetails'] as String?,
        deliveryReference: json['deliveryReference'] as String?,
        // Solo en el panel (`adminOrderJson`), si el cliente guardó su
        // ubicación.
        deliveryLocation: switch (json['deliveryLocation']) {
          {'latitude': final num latitude, 'longitude': final num longitude} =>
            (latitude: latitude.toDouble(), longitude: longitude.toDouble()),
          _ => null,
        },
        pickupCode: json['pickupCode'] as String?,
        deliveryCode: json['deliveryCode'] as String?,
        hasDeliveryCode:
            json['hasDeliveryCode'] == true || json['deliveryCode'] != null,
        deliveredWithoutCodeReason:
            json['deliveredWithoutCodeReason'] as String?,
        pointsEarned: json['pointsEarned'] as int?,
        // Sin los campos (un servidor anterior), sin vale.
        rewardDiscountCents: switch (json['rewardDiscount']) {
          final String discount => parseCents(discount),
          _ => 0,
        },
        rewardVoucherName: json['rewardVoucherName'] as String?,
        readyForPickupAt: switch (json['readyForPickupAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
        createdAt: DateTime.parse(createdAt),
        lines: [for (final item in items) OrderLine.fromJson(item)],
        // Los que esta versión de la app no conoce, no se ofrecen.
        allowedNextStatuses: switch (json['allowedNextStatuses']) {
          final List<Object?> names => [
            for (final name in names) ?statuses[name],
          ],
          _ => const [],
        },
        // Solo al crearlo: lo que se cobró distinto de lo que mostraba el
        // carrito.
        priceChanges: switch (json['priceChanges']) {
          final List<Object?> changes => [
            for (final change in changes) PriceChange.fromJson(change),
          ],
          _ => const [],
        },
        // El envío acordado (sin los campos, un servidor anterior: sin
        // envío).
        deliveryFeeStatus: switch (json['deliveryFeeStatus']) {
          final String name =>
            DeliveryFeeStatus.values.asNameMap()[name] ??
                DeliveryFeeStatus.notNeeded,
          _ => DeliveryFeeStatus.notNeeded,
        },
        deliveryFeeCents: switch (json['deliveryFee']) {
          final String fee => parseCents(fee),
          _ => 0,
        },
        deliveryFeeEstimateCents: switch (json['deliveryFeeEstimate']) {
          final String estimate => parseCents(estimate),
          _ => null,
        },
        deliveryFeeOffers: switch (json['deliveryFeeOffers']) {
          final List<Object?> offers => [
            for (final offer in offers) DeliveryFeeOffer.fromJson(offer),
          ],
          _ => const [],
        },
        counterOffersLeft: json['counterOffersLeft'] as int? ?? 0,
        cancelReason: json['cancelReason'] as String?,
        // Solo en el panel.
        deliveryDistanceKm: (json['deliveryDistanceKm'] as num?)?.toDouble(),
        // También solo al crearlo: p. ej. un regalo que se agotó al pedir.
        notices: switch (json['notices']) {
          final List<Object?> notices => [
            for (final notice in notices)
              if (notice is String) notice,
          ],
          _ => const [],
        },
      );
    }
    throw FormatException('No es un pedido', json);
  }

  final String id;

  /// El número que se le dice al cliente ("Pedido N.º 1024"), correlativo.
  /// Null solo con un servidor anterior.
  final int? number;

  /// "Pedido N.º 1024", o "Pedido" sin número.
  String get title => switch (number) {
    final number? => 'Pedido N.º $number',
    null => 'Pedido',
  };

  final OrderStatus status;
  final FulfillmentType fulfillmentType;

  /// Lo que se cobró: [subtotalCents] (los precios normales, sin los
  /// regalos) menos [discountCents] (lo que ahorraron las promociones).
  final int totalCents;
  final int? _subtotalCents;
  int get subtotalCents => _subtotalCents ?? totalCents;
  final int discountCents;

  /// Solo a domicilio.
  final String? deliveryAddress;

  /// La copia de la dirección guardada con que se pidió: su nombre ("Casa",
  /// "Trabajo" o el de una "Otra"), el departamento o piso y la referencia.
  /// Null en los pedidos de antes, con la dirección en texto.
  final String? deliveryAddressLabel;
  final String? deliveryDetails;
  final String? deliveryReference;

  /// Dónde queda, si el cliente guardó la ubicación. Solo la ve el panel.
  final ({double latitude, double longitude})? deliveryLocation;

  /// "Casa · Av. Arequipa 1234, Lince, Dpto 402": el nombre, la dirección y
  /// el detalle, lo que haya. Null si no es a domicilio.
  String? get deliverySummary {
    final address = deliveryAddress;
    if (address == null) return null;
    final line = [address, ?deliveryDetails].join(', ');
    return switch (deliveryAddressLabel) {
      final label? => '$label · $line',
      null => line,
    };
  }

  /// Solo en recojo: el código que el cliente muestra en caja. Lo reciben el
  /// dueño del pedido y el personal que ve los pedidos.
  final String? pickupCode;

  /// Solo a domicilio: el código que el cliente le da al repartidor. Lo
  /// recibe solo el dueño del pedido; el panel nunca lo ve.
  final String? deliveryCode;

  /// Si entregarlo pide el código de entrega (los pedidos de antes no lo
  /// tienen). Lo sabe también el panel, para pedírselo al cliente.
  final bool hasDeliveryCode;

  /// Si se entregó sin el código de entrega: por qué.
  final String? deliveredWithoutCodeReason;

  /// Los puntos de recompensas que dio al entregarse (null antes).
  final int? pointsEarned;

  /// Lo que descontó el vale de recompensas (va incluido en
  /// [discountCents]).
  final int rewardDiscountCents;

  /// El nombre del vale que usó, si usó uno.
  final String? rewardVoucherName;

  /// Cuándo quedó listo para recoger.
  final DateTime? readyForPickupAt;

  final DateTime createdAt;
  final List<OrderLine> lines;

  /// A qué estados puede pasar, según el flujo de su tipo de entrega. Lo
  /// calcula el servidor: el panel arma sus botones con esto.
  final List<OrderStatus> allowedNextStatuses;

  /// El estado como lo lee la persona ("Recogido" en recojo).
  String get statusLabel => fulfillmentType.labelOf(status);

  /// Los productos que se cobraron a otro precio que el del carrito (p. ej.
  /// terminó una promoción). Solo viene al crear el pedido.
  final List<PriceChange> priceChanges;

  /// Los avisos del cobro (p. ej. "Solo quedaba 1 de Sal 1 kg para
  /// regalo"). Solo vienen al crear el pedido.
  final List<String> notices;

  /// En qué está el envío que acuerdan la tienda y el cliente (solo a
  /// domicilio con una dirección guardada).
  final DeliveryFeeStatus deliveryFeeStatus;

  /// El costo del envío vigente: la última propuesta de la tienda; ya
  /// aceptado, el acordado (y entonces va sumado a [totalCents]).
  final int deliveryFeeCents;

  /// El estimado que vio el cliente al pedir, si lo hubo.
  final int? deliveryFeeEstimateCents;

  /// Las propuestas, en orden.
  final List<DeliveryFeeOffer> deliveryFeeOffers;

  /// Cuántas veces más puede proponer otro monto el cliente.
  final int counterOffersLeft;

  /// Por qué se canceló, si quien lo canceló lo dijo.
  final String? cancelReason;

  /// A cuántos km queda la dirección, por calles (solo en el panel).
  final double? deliveryDistanceKm;

  /// Si el envío todavía no está acordado: el total no lo suma.
  bool get deliveryFeePending =>
      status != OrderStatus.cancelled &&
      const {
        DeliveryFeeStatus.toQuote,
        DeliveryFeeStatus.waitingCustomer,
        DeliveryFeeStatus.customerCountered,
      }.contains(deliveryFeeStatus);

  /// La última propuesta de la tienda (la que se acepta o se negocia).
  DeliveryFeeOffer? get lastStoreOffer =>
      deliveryFeeOffers.where((offer) => !offer.fromCustomer).lastOrNull;

  /// La última propuesta, de cualquiera de los dos (la que se rechaza).
  DeliveryFeeOffer? get lastOffer => deliveryFeeOffers.lastOrNull;
}

/// En qué está el envío de un pedido (como `DeliveryFeeStatus` en
/// apps/server).
enum DeliveryFeeStatus {
  /// Recojo, los pedidos de antes y los con la dirección en texto.
  notNeeded,

  /// La tienda tiene que poner el costo.
  toQuote,

  /// La tienda propuso y espera al cliente.
  waitingCustomer,

  /// El cliente propuso otro monto y espera a la tienda.
  customerCountered,
  accepted,
}

/// Una propuesta del envío: de la tienda o del cliente, con su comentario.
class DeliveryFeeOffer {
  const DeliveryFeeOffer({
    required this.id,
    required this.fromCustomer,
    required this.amountCents,
    required this.createdAt,
    this.comment,
  });

  factory DeliveryFeeOffer.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'fromCustomer': final bool fromCustomer,
          'amount': final String amount,
          'createdAt': final String createdAt,
        } &&
        final Map<Object?, Object?> map =>
      DeliveryFeeOffer(
        id: id,
        fromCustomer: fromCustomer,
        amountCents: parseCents(amount),
        comment: map['comment'] as String?,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw FormatException('No es una propuesta del envío', json),
  };

  final String id;
  final bool fromCustomer;
  final int amountCents;
  final String? comment;
  final DateTime createdAt;
}

/// Un producto que se cobró distinto de lo que mostraba el carrito: el
/// total de la línea (si el carrito tenía la cotización) o el precio por
/// unidad.
class PriceChange {
  const PriceChange({
    required this.productId,
    required this.name,
    this.shownUnitPriceCents,
    this.unitPriceCents,
    this.shownLineTotalCents,
    this.lineTotalCents,
  });

  factory PriceChange.fromJson(Object? json) => switch (json) {
    {
      'productId': final String productId,
      'name': final String name,
      'shownLineTotal': final String shown,
      'lineTotal': final String lineTotal,
    } =>
      PriceChange(
        productId: productId,
        name: name,
        shownLineTotalCents: parseCents(shown),
        lineTotalCents: parseCents(lineTotal),
      ),
    {
      'productId': final String productId,
      'name': final String name,
      'shownUnitPrice': final String shown,
      'unitPrice': final String unitPrice,
    } =>
      PriceChange(
        productId: productId,
        name: name,
        shownUnitPriceCents: parseCents(shown),
        unitPriceCents: parseCents(unitPrice),
      ),
    _ => throw FormatException('No es un cambio de precio', json),
  };

  final String productId;
  final String name;
  final int? shownUnitPriceCents;
  final int? unitPriceCents;
  final int? shownLineTotalCents;
  final int? lineTotalCents;
}

/// Una promoción que se aplicó a una línea ("2x1") y cuánto ahorró.
typedef AppliedPromotion = ({String label, int savedCents});

/// Una línea del pedido, con lo que se cobró: el precio normal, el
/// unitario (con el precio especial y los %), el total de la línea (con
/// el NxM o la unidad extra) y las promociones que se le aplicaron. Un
/// regalo va en su propia línea, en 0.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPriceCents,
    this._listUnitPriceCents,
    this._lineTotalCents,
    this.isGift = false,
    this.fromReward = false,
    this.promotions = const [],
  });

  factory OrderLine.fromJson(Object? json) => switch (json) {
    {
          'productId': final String productId,
          'quantity': final int quantity,
          'unitPrice': final String unitPrice,
          'product': {'name': final String name},
        } &&
        final Map<Object?, Object?> map =>
      OrderLine(
        productId: productId,
        name: name,
        quantity: quantity,
        unitPriceCents: parseCents(unitPrice),
        // Sin los campos (un servidor anterior), el unitario por la
        // cantidad.
        listUnitPriceCents: switch (map['listUnitPrice']) {
          final String price => parseCents(price),
          _ => null,
        },
        lineTotalCents: switch (map['lineTotal']) {
          final String total => parseCents(total),
          _ => null,
        },
        isGift: map['isGift'] == true,
        fromReward: map['fromReward'] == true,
        promotions: switch (map['promotions']) {
          final List<Object?> list => [
            for (final item in list)
              switch (item) {
                {'label': final String label, 'saved': final String saved} => (
                  label: label,
                  savedCents: parseCents(saved),
                ),
                _ => throw FormatException('No es una promoción', item),
              },
          ],
          _ => const [],
        },
      ),
    _ => throw FormatException('No es una línea de pedido', json),
  };

  final String productId;
  final String name;
  final int quantity;
  final int unitPriceCents;

  final int? _listUnitPriceCents;
  int get listUnitPriceCents => _listUnitPriceCents ?? unitPriceCents;

  final int? _lineTotalCents;
  int get lineTotalCents => _lineTotalCents ?? unitPriceCents * quantity;

  final bool isGift;

  /// Un regalo que puso un vale de recompensas (producto gratis).
  final bool fromReward;
  final List<AppliedPromotion> promotions;
}
