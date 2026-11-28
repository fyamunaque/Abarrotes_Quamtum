// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../generated/protocol.dart';
import 'inventory_service.dart';

/// Una línea de la entrada, tal como llega: el SKU del producto y cuántas
/// unidades llegaron (cada SKU una vez; la app ya juntó los repetidos).
typedef ReceiptItem = ({String sku, int quantity});

/// Una línea resuelta: el producto de ese SKU (con el stock de antes de la
/// entrada), cuánto llega y cómo queda el stock.
typedef ReceiptLine = ({Product product, int quantity, int newStock});

/// Por qué no se puede cargar una línea.
typedef ReceiptProblem = ({String sku, String message});

typedef ReceiptCheck = ({
  List<ReceiptLine> lines,
  List<ReceiptProblem> problems,
});

/// El motivo de cada movimiento de la entrada, con la referencia del
/// proveedor si la hay, para encontrarla en el historial.
String receiptReason(String? reference) => reference == null
    ? 'Entrada de mercadería'
    : 'Entrada de mercadería · $reference';

/// Entradas de mercadería del proveedor: muchas entradas de stock de una vez,
/// todas o ninguna.
class Receipts {
  const Receipts(this._inventory);

  final InventoryService _inventory;

  /// La vista previa: qué producto es cada SKU, cómo quedaría su stock y qué
  /// líneas no se pueden cargar. No cambia nada.
  Future<ReceiptCheck> check(Session session, List<ReceiptItem> items) async {
    final products = await Product.db.find(
      session,
      where: (product) => product.sku.inSet(_skus(items)),
    );
    return _match(items, products);
  }

  /// Carga la entrada en una transacción: un movimiento `incoming` por línea.
  /// Vuelve a validar (alguien pudo dar de baja un producto después de la
  /// vista previa) y, con algún problema, responde 400 sin cambiar nada.
  Future<List<ReceiptLine>> receive(
    Session session,
    List<ReceiptItem> items, {
    String? reference,
    required User by,
  }) => session.db.transaction((transaction) async {
    // Bloqueados siempre en el mismo orden (por id): dos cargas a la vez se
    // esperan en lugar de trabarse.
    final products = await Product.db.find(
      session,
      where: (product) => product.sku.inSet(_skus(items)),
      orderBy: (product) => product.id,
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    final checked = _match(items, products);
    if (checked.problems.isNotEmpty) {
      throw ApiException(
        400,
        'La entrada tiene problemas: corrige el archivo y vuelve a cargarla',
        details: {
          'problems': checked.problems.map(receiptProblemJson).toList(),
        },
      );
    }
    final reason = receiptReason(reference);
    return [
      for (final line in checked.lines)
        (
          product: line.product,
          quantity: line.quantity,
          newStock: (await _inventory.record(
            session,
            (
              productId: line.product.id!,
              type: MovementType.incoming,
              quantity: line.quantity,
              reason: reason,
            ),
            by: by,
            transaction: transaction,
          )).product!.currentStock,
        ),
    ];
  });

  static Set<String> _skus(List<ReceiptItem> items) => {
    for (final item in items) item.sku,
  };

  /// Cada línea con su producto, en el orden en que llegaron. Un SKU que no
  /// existe o un producto dado de baja es un problema.
  static ReceiptCheck _match(List<ReceiptItem> items, List<Product> products) {
    final bySku = {for (final product in products) product.sku: product};
    final lines = <ReceiptLine>[];
    final problems = <ReceiptProblem>[];
    for (final item in items) {
      switch (bySku[item.sku]) {
        case null:
          problems.add((
            sku: item.sku,
            message: 'No hay un producto con el código ${item.sku}',
          ));
        case Product(active: false):
          problems.add((
            sku: item.sku,
            message: 'El producto ${item.sku} está dado de baja',
          ));
        case final product:
          lines.add((
            product: product,
            quantity: item.quantity,
            newStock: product.currentStock + item.quantity,
          ));
      }
    }
    return (lines: lines, problems: problems);
  }
}

/// Un problema como lo lee la app.
Map<String, Object?> receiptProblemJson(ReceiptProblem problem) => {
  'sku': problem.sku,
  'message': problem.message,
};
