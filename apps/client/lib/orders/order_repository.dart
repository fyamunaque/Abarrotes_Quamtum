import '../common/page_list.dart';
import 'fulfillment.dart';
import 'order.dart';
import 'order_filter.dart';
import 'quote.dart';

/// Lo que se pide de un producto. [shownUnitPriceCents] es el precio que
/// mostraba el carrito y [shownLineTotalCents], el total de la línea de la
/// cotización (con sus promociones), si la había: el servidor nunca los
/// cobra, solo los compara y avisa si cambiaron (`Order.priceChanges`).
typedef OrderLineRequest = ({
  String productId,
  int quantity,
  int? shownUnitPriceCents,
  int? shownLineTotalCents,
});

/// Un producto del carrito para cotizar.
typedef QuoteLineRequest = ({String productId, int quantity});

/// Qué pasa con un pedido cuyo envío el cliente no acepta (`then` en
/// `POST /orders/:id/delivery-fee/reject`).
enum DeliveryFeeRejection { cancel, pickup }

/// Los pedidos de la cuenta. Las rutas piden el ID token de Firebase. Los
/// errores salen como `ApiFailure` (p. ej. 409 si un producto ya no tiene
/// stock, con el mensaje del servidor).
abstract interface class OrderRepository {
  /// Crea el pedido (`POST /orders`); queda pendiente de confirmación. A
  /// domicilio va a la dirección guardada [addressId] (sin ella, a la
  /// principal; sin ninguna, 400 "Agrega una dirección de entrega"); con
  /// recojo en tienda no lleva dirección (el servidor le genera su código). Con [voucherId], un vale de recompensas
  /// de la cuenta (400 con el porqué si no sirve).
  Future<Order> place(
    String idToken, {
    FulfillmentType fulfillmentType = FulfillmentType.delivery,
    String? addressId,
    required List<OrderLineRequest> lines,
    String? voucherId,
  });

  /// Cómo se cobraría [lines] hoy (`POST /orders/quote`), sin guardar
  /// nada. Con [idToken], con las promociones de esa cuenta (p. ej. las
  /// VIP) y sus vales; con [voucherId], aplica ese vale. Sin él, las de
  /// todos.
  Future<Quote> quote(
    List<QuoteLineRequest> lines, {
    String? idToken,
    String? voucherId,
    String? addressId,
  });

  /// El cliente acepta la propuesta [offerId] de la tienda: el envío queda
  /// acordado y se suma al total. Devuelve el pedido como queda.
  Future<Order> acceptDeliveryFee(
    String idToken,
    String orderId, {
    required String offerId,
  });

  /// El cliente propone [amountCents] (menos que la propuesta [offerId] de
  /// la tienda), con un comentario opcional.
  Future<Order> counterDeliveryFee(
    String idToken,
    String orderId, {
    required String offerId,
    required int amountCents,
    String? comment,
  });

  /// El cliente no acepta el envío ([offerId], la última propuesta): el
  /// pedido se cancela o pasa a recojo en tienda, según [then].
  Future<Order> rejectDeliveryFee(
    String idToken,
    String orderId, {
    required String offerId,
    required DeliveryFeeRejection then,
  });

  /// Una página de los pedidos propios, los más recientes primero, con la
  /// búsqueda y los filtros de [filter].
  Future<PageList<Order>> mine(
    String idToken, {
    int page = 1,
    MyOrdersFilter filter = allMyOrders,
  });
}
