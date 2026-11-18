import '../common/api_client.dart';
import '../common/days.dart';
import '../common/page_list.dart';
import 'fulfillment.dart';
import 'order.dart';
import 'order_filter.dart';
import 'order_repository.dart';
import 'quote.dart';

/// [OrderRepository] contra `POST /orders`, `POST /orders/quote` y
/// `GET /orders/mine`.
class HttpOrderRepository implements OrderRepository {
  HttpOrderRepository(this._api);

  final ApiClient _api;

  static const pageSize = 10;

  @override
  Future<Order> place(
    String idToken, {
    FulfillmentType fulfillmentType = FulfillmentType.delivery,
    String? addressId,
    required List<OrderLineRequest> lines,
    String? voucherId,
  }) async {
    final json = await _api.post(
      '/orders',
      {
        'fulfillmentType': fulfillmentType.name,
        // La dirección guardada, solo a domicilio (sin ella, el servidor
        // usa la principal).
        if (fulfillmentType == FulfillmentType.delivery)
          'addressId': ?addressId,
        'items': [
          for (final line in lines)
            {
              'productId': line.productId,
              'quantity': line.quantity,
              if (line.shownUnitPriceCents case final cents?)
                'unitPrice': cents / 100,
              if (line.shownLineTotalCents case final cents?)
                'lineTotal': cents / 100,
            },
        ],
        'voucherId': ?voucherId,
      },
      idToken: idToken,
      fallback: 'No se pudo hacer el pedido.',
    );
    return decodeResponse(() => Order.fromJson(json));
  }

  @override
  Future<Quote> quote(
    List<QuoteLineRequest> lines, {
    String? idToken,
    String? voucherId,
  }) async {
    final json = await _api.post(
      '/orders/quote',
      {
        'items': [
          for (final line in lines)
            {'productId': line.productId, 'quantity': line.quantity},
        ],
        'voucherId': ?voucherId,
      },
      idToken: idToken,
      fallback: 'No pudimos calcular las promociones.',
    );
    return decodeResponse(() => Quote.fromJson(json).forRequest(lines));
  }

  @override
  Future<PageList<Order>> mine(
    String idToken, {
    int page = 1,
    MyOrdersFilter filter = allMyOrders,
  }) async {
    final json = await _api.get(
      '/orders/mine',
      query: {
        'page': '$page',
        'limit': '$pageSize',
        if (filter.search.trim().isNotEmpty) 'search': filter.search.trim(),
        'state': ?filter.progress?.name,
        'fulfillmentType': ?filter.fulfillmentType?.name,
        if (filter.from case final from?) 'from': formatDay(from),
        if (filter.to case final to?) 'to': formatDay(to),
      },
      idToken: idToken,
      fallback: 'No se pudieron cargar tus pedidos.',
    );
    return decodeResponse(() => decodePage(json, Order.fromJson));
  }
}
