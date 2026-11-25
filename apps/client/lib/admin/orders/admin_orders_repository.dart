import '../../common/api_client.dart';
import '../../common/page_list.dart';
import '../../orders/fulfillment.dart';
import '../../orders/order_status.dart';
import 'admin_order.dart';

/// Los pedidos de todos los clientes (solo admin y staff). Los errores salen
/// como `ApiFailure`.
abstract interface class AdminOrdersRepository {
  /// Una página, los más recientes primero. Con [status] o
  /// [fulfillmentType], solo los de ese estado o tipo de entrega. [limit],
  /// cuántos por página (hasta 100; por defecto 20).
  Future<PageList<AdminOrder>> list({
    int page = 1,
    OrderStatus? status,
    FulfillmentType? fulfillmentType,
    int? number,
    int? limit,
  });

  /// Cambia el estado. Si el estado actual no lo permite (p. ej. otra persona
  /// ya lo cambió), `ApiFailure` 400 con el motivo. Recoger un pedido en
  /// caja lleva el [pickupCode] que muestra el cliente, y entregar uno a
  /// domicilio, el [deliveryCode] que el cliente le da al repartidor o,
  /// sin él (solo con `staff.manage`), [withoutCodeReason]: por qué. Al
  /// cancelar, [cancelReason] (de 5 a 200 caracteres, opcional) lo ve el
  /// cliente.
  Future<AdminOrder> changeStatus(
    String id,
    OrderStatus status, {
    String? pickupCode,
    String? deliveryCode,
    String? withoutCodeReason,
    String? cancelReason,
  });

  /// Propone el costo del envío ([amountCents], de S/ 0 a S/ 200) al
  /// cliente; reemplaza la propuesta anterior si el cliente no respondió.
  Future<AdminOrder> proposeDeliveryFee(String id, int amountCents);

  /// Acepta la contrapropuesta [offerId] del cliente: el envío queda
  /// acordado con ese monto.
  Future<AdminOrder> acceptCounter(String id, {required String offerId});
}

class HttpAdminOrdersRepository implements AdminOrdersRepository {
  HttpAdminOrdersRepository(this._api);

  final AuthedApi _api;

  static const pageSize = 20;

  @override
  Future<PageList<AdminOrder>> list({
    int page = 1,
    OrderStatus? status,
    FulfillmentType? fulfillmentType,
    int? number,
    int? limit,
  }) async {
    final json = await _api.get(
      '/orders',
      query: {
        'page': '$page',
        'limit': '${limit ?? pageSize}',
        'status': ?status?.name,
        'fulfillmentType': ?fulfillmentType?.name,
        if (number != null) 'number': '$number',
      },
      fallback: 'No se pudieron cargar los pedidos.',
    );
    return decodeResponse(() => decodePage(json, AdminOrder.fromJson));
  }

  @override
  Future<AdminOrder> changeStatus(
    String id,
    OrderStatus status, {
    String? pickupCode,
    String? deliveryCode,
    String? withoutCodeReason,
    String? cancelReason,
  }) async {
    final json = await _api.patch('/orders/${Uri.encodeComponent(id)}/status', {
      'status': status.name,
      'pickupCode': ?pickupCode,
      'deliveryCode': ?deliveryCode,
      'withoutCodeReason': ?withoutCodeReason,
      'cancelReason': ?cancelReason,
    }, fallback: 'No se pudo cambiar el estado.');
    return decodeResponse(() => AdminOrder.fromJson(json));
  }

  @override
  Future<AdminOrder> proposeDeliveryFee(String id, int amountCents) async {
    final json = await _api.post(
      '/orders/${Uri.encodeComponent(id)}/delivery-fee',
      {'amount': amountCents / 100},
      fallback: 'No se pudo enviar el costo del envío.',
    );
    return decodeResponse(() => AdminOrder.fromJson(json));
  }

  @override
  Future<AdminOrder> acceptCounter(String id, {required String offerId}) async {
    final json = await _api.post(
      '/orders/${Uri.encodeComponent(id)}/delivery-fee/accept-counter',
      {'offerId': offerId},
      fallback: 'No se pudo aceptar la propuesta.',
    );
    return decodeResponse(() => AdminOrder.fromJson(json));
  }
}
