import '../../common/api_client.dart';
import '../../common/days.dart';
import '../../common/page_list.dart';
import 'movement.dart';
import 'receipt.dart';

/// El historial de inventario y registrar movimientos (solo admin y staff).
/// Los errores salen como `ApiFailure` (p. ej. 409 si una salida deja el
/// stock en negativo).
abstract interface class InventoryRepository {
  /// Una página, el más reciente primero. Con [origin], solo los de pedidos
  /// o los manuales; con [categoryId], los de sus productos; [search], por
  /// nombre o SKU del producto, o el N.º del pedido. [from] y [to] son días
  /// de la tienda, ambos incluidos.
  Future<PageList<Movement>> movements({
    int page = 1,
    String? search,
    MovementOrigin? origin,
    String? categoryId,
    DateTime? from,
    DateTime? to,
  });

  Future<Movement> record(MovementInput input);

  /// La vista previa de una entrada de mercadería: qué producto es cada SKU,
  /// cómo queda su stock y qué no se puede cargar. No cambia nada.
  Future<ReceiptPreview> previewReceipt(List<ReceiptItem> items);

  /// Carga la entrada, toda o nada, con la [reference] del proveedor. Lanza
  /// [ReceiptRejected] si alguna línea tiene un problema.
  Future<ReceiptPreview> receive(List<ReceiptItem> items, {String? reference});
}

class HttpInventoryRepository implements InventoryRepository {
  HttpInventoryRepository(this._api);

  final AuthedApi _api;

  static const pageSize = 20;

  @override
  Future<PageList<Movement>> movements({
    int page = 1,
    String? search,
    MovementOrigin? origin,
    String? categoryId,
    DateTime? from,
    DateTime? to,
  }) async {
    final json = await _api.get(
      '/inventory/movements',
      query: {
        'page': '$page',
        'limit': '$pageSize',
        if (search != null && search.isNotEmpty) 'search': search,
        'origin': ?origin?.name,
        'categoryId': ?categoryId,
        if (from != null) 'from': formatDay(from),
        if (to != null) 'to': formatDay(to),
      },
      fallback: 'No se pudo cargar el historial.',
    );
    return decodeResponse(() => decodePage(json, Movement.fromJson));
  }

  @override
  Future<Movement> record(MovementInput input) async {
    final json = await _api.post(
      '/inventory/movements',
      input.toJson(),
      fallback: 'No se pudo registrar el movimiento.',
    );
    return decodeResponse(() => Movement.fromJson(json));
  }

  @override
  Future<ReceiptPreview> previewReceipt(List<ReceiptItem> items) async {
    final json = await _api.post('/inventory/receipts', {
      'items': _itemsJson(items),
      'dryRun': true,
    }, fallback: 'No se pudo revisar la entrada.');
    return decodeResponse(
      () => ReceiptPreview.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<ReceiptPreview> receive(
    List<ReceiptItem> items, {
    String? reference,
  }) async {
    final Object? json;
    try {
      json = await _api.post('/inventory/receipts', {
        'reference': ?reference,
        'items': _itemsJson(items),
        'dryRun': false,
      }, fallback: 'No se pudo cargar la entrada.');
    } on ApiFailure catch (failure) {
      if (failure.details['problems'] case final List<Object?> problems
          when failure.status == 400) {
        throw ReceiptRejected(
          decodeResponse(() => receiptProblemsFromJson(problems)),
        );
      }
      rethrow;
    }
    return decodeResponse(
      () => ReceiptPreview.fromJson(json as Map<String, dynamic>),
    );
  }

  static List<Map<String, Object>> _itemsJson(List<ReceiptItem> items) => [
    for (final (:sku, :quantity) in items) {'sku': sku, 'quantity': quantity},
  ];
}
