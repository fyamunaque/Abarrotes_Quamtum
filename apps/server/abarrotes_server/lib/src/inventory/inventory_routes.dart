import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/pagination.dart';
import '../generated/protocol.dart';
import 'inventory_service.dart';
import 'receipts.dart';
import 'stock_alerts.dart';
import 'stock_alerts_json.dart';

/// Rutas de inventario: verlo pide `inventory.view`; registrar un movimiento
/// o cargar una entrada de mercadería, `inventory.adjust`.
List<RouteEntry> inventoryRoutes(
  InventoryService inventory,
  StockAlerts alerts,
  Guards guards,
) {
  Route view(Method method, ApiHandler handler) =>
      guards.require(Permission.inventoryView, ApiRoute(method, handler));
  Route adjust(Method method, ApiHandler handler) =>
      guards.require(Permission.inventoryAdjust, ApiRoute(method, handler));
  final receipts = Receipts(inventory);

  return [
    (
      '/inventory/receipts',
      adjust(Method.post, (session, request) async {
        final (:reference, :items, :dryRun) = _readReceipt(
          await readJsonBody(request),
        );
        if (dryRun) {
          final checked = await receipts.check(session, items);
          return jsonResponse(
            200,
            _receiptJson(checked.lines, checked.problems),
          );
        }
        final lines = await receipts.receive(
          session,
          items,
          reference: reference,
          by: request.currentUser,
        );
        return jsonResponse(201, _receiptJson(lines, const []));
      }),
    ),
    (
      '/inventory/movements',
      adjust(Method.post, (session, request) async {
        final input = _readMovement(await readJsonBody(request));
        final movement = await inventory.record(
          session,
          input,
          by: request.currentUser,
        );
        return jsonResponse(201, {
          ...movementJson(movement),
          // El producto como quedó después del movimiento.
          'product': {
            ..._productJson(movement.product!),
            'currentStock': movement.product!.currentStock,
          },
        });
      }),
    ),
    (
      '/inventory/movements',
      view(Method.get, (session, request) async {
        final query = InputReader.query(
          request,
          allowed: {
            ...PageQuery.fields,
            'productId',
            'origin',
            'categoryId',
            'search',
            'from',
            'to',
          },
        );
        final page = PageQuery.read(query);
        final productId = query.uuid('productId', required: false);
        final origin = query.oneOf(
          'origin',
          MovementOrigin.values,
          required: false,
        );
        final categoryId = query.uuid('categoryId', required: false);
        final search = query.text('search', maxLength: 100, required: false);
        final from = query.day('from', required: false);
        final to = query.day('to', required: false);
        query.check();

        final (list, total) = await inventory.list(
          session,
          page,
          productId: productId,
          origin: origin,
          categoryId: categoryId,
          search: search,
          from: from,
          to: to,
        );
        return jsonResponse(
          200,
          page.wrap(list.map(movementJson).toList(), total),
        );
      }),
    ),
    (
      '/inventory/alerts/low-stock',
      view(Method.get, (session, request) async {
        InputReader.query(request, allowed: const {}).check();
        return jsonResponse(
          200,
          lowStockReportJson(await alerts.lowStock(session)),
        );
      }),
    ),
    (
      '/inventory/alerts/expiring',
      view(Method.get, (session, request) async {
        final query = InputReader.query(request, allowed: const {'days'});
        final days =
            query.integer('days', min: 1, max: 365, required: false) ?? 7;
        query.check();

        return jsonResponse(
          200,
          expiringReportJson(await alerts.expiring(session, days)),
        );
      }),
    ),
  ];
}

/// Body de POST /inventory/movements. Entrada y salida llevan una cantidad
/// positiva; el ajuste, la corrección con signo (distinta de 0) y su motivo.
MovementInput _readMovement(Object? json) {
  final body = InputReader.body(
    json,
    allowed: const {'productId', 'type', 'quantity', 'reason'},
  );
  final productId = body.uuid('productId');
  final type = body.oneOf('type', MovementType.values);
  final quantity = body.integer(
    'quantity',
    min: -_maxQuantity,
    max: _maxQuantity,
  );
  final reason = body.text('reason', maxLength: 300, nullable: true);
  if (type == MovementType.adjustment) {
    if (quantity == 0) body.reject('quantity no puede ser 0 en un ajuste');
    if (reason == null) body.reject('reason es obligatorio en un ajuste');
  } else if (type != null && quantity != null && quantity < 1) {
    body.reject('quantity debe ser mayor que 0 en una ${_typeLabel[type]}');
  }
  body.check();
  return (
    productId: productId!,
    type: type!,
    quantity: quantity!,
    reason: reason,
  );
}

/// Body de POST /inventory/receipts: `{reference?, items: [{sku, quantity}],
/// dryRun}`, de 1 a 500 ítems, cada SKU una vez y cantidades de 1 a
/// [_maxQuantity], el tope de un movimiento suelto.
({String? reference, List<ReceiptItem> items, bool dryRun}) _readReceipt(
  Object? json,
) {
  final body = InputReader.body(
    json,
    allowed: const {'reference', 'items', 'dryRun'},
  );
  final reference = body.text(
    'reference',
    maxLength: 80,
    required: false,
    nullable: true,
  );
  final readers = body.objects(
    'items',
    allowed: const {'sku', 'quantity'},
    min: 1,
    max: 500,
  );
  final items = [
    for (final item in readers ?? const <InputReader>[])
      (
        sku: item.text('sku', maxLength: 50),
        quantity: item.integer('quantity', min: 1, max: _maxQuantity),
      ),
  ];
  final seen = <String>{};
  final repeated = <String>{};
  for (final (:sku, quantity: _) in items) {
    if (sku != null && !seen.add(sku) && repeated.add(sku)) {
      body.reject('items repite el código $sku');
    }
  }
  final dryRun = body.boolean('dryRun');
  body.check();
  return (
    reference: reference,
    items: [
      for (final item in items) (sku: item.sku!, quantity: item.quantity!),
    ],
    dryRun: dryRun!,
  );
}

/// La entrada como la lee la app: cada línea con su producto y el stock de
/// antes y de después, y los problemas.
Map<String, Object?> _receiptJson(
  List<ReceiptLine> lines,
  List<ReceiptProblem> problems,
) => {
  'items': [
    for (final line in lines)
      {
        'sku': line.product.sku,
        'productId': line.product.id.toString(),
        'name': line.product.name,
        'quantity': line.quantity,
        'currentStock': line.product.currentStock,
        'newStock': line.newStock,
      },
  ],
  'problems': problems.map(receiptProblemJson).toList(),
};

const _maxQuantity = 1000000;
const _typeLabel = {
  MovementType.incoming: 'entrada',
  MovementType.outgoing: 'salida',
};

/// Un movimiento como lo lee la app (`Movement.fromJson`), con el tipo en
/// minúsculas (`incoming`, `outgoing`, `adjustment`).
Map<String, Object?> movementJson(InventoryMovement movement) => {
  'id': movement.id.toString(),
  'type': movement.type.name,
  'quantity': movement.quantity,
  'reason': movement.reason,
  'createdAt': movement.createdAt.toUtc().toIso8601String(),
  'product': _productJson(movement.product!),
  // Quién lo originó: el cliente del pedido o el staff que lo registró.
  'user': {'id': movement.user!.id.toString(), 'name': movement.user!.name},
  // El pedido que lo originó; null si se registró a mano.
  'order': switch (movement.order) {
    final order? => {'id': order.id.toString(), 'number': order.number},
    null => null,
  },
};

Map<String, Object?> _productJson(Product product) => {
  'id': product.id.toString(),
  'name': product.name,
  'sku': product.sku,
};
