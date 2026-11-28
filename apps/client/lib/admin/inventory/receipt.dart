/// Una línea de la entrada que se manda al servidor: el SKU del producto y
/// cuántas unidades llegaron (cada SKU una vez).
typedef ReceiptItem = ({String sku, int quantity});

/// Por qué el servidor no puede cargar un SKU (no existe, o el producto está
/// dado de baja).
typedef ReceiptProblem = ({String sku, String message});

/// Una línea de la vista previa: qué producto es el SKU, cuánto llega y cómo
/// queda su stock.
class ReceiptPreviewLine {
  const ReceiptPreviewLine({
    required this.sku,
    required this.productId,
    required this.name,
    required this.quantity,
    required this.currentStock,
    required this.newStock,
  });

  factory ReceiptPreviewLine.fromJson(Map<String, dynamic> json) =>
      ReceiptPreviewLine(
        sku: json['sku'] as String,
        productId: json['productId'] as String,
        name: json['name'] as String,
        quantity: json['quantity'] as int,
        currentStock: json['currentStock'] as int,
        newStock: json['newStock'] as int,
      );

  final String sku;
  final String productId;
  final String name;
  final int quantity;
  final int currentStock;
  final int newStock;
}

/// La entrada como la ve el servidor: sus líneas y sus problemas. Es la
/// vista previa o, al cargarla, lo que se cargó.
class ReceiptPreview {
  const ReceiptPreview({required this.lines, required this.problems});

  factory ReceiptPreview.fromJson(Map<String, dynamic> json) => ReceiptPreview(
    lines: [
      for (final line in json['items'] as List)
        ReceiptPreviewLine.fromJson(line as Map<String, dynamic>),
    ],
    problems: receiptProblemsFromJson(json['problems'] as List),
  );

  final List<ReceiptPreviewLine> lines;
  final List<ReceiptProblem> problems;

  /// Cuántas unidades llegan en total.
  int get units => lines.fold(0, (sum, line) => sum + line.quantity);
}

List<ReceiptProblem> receiptProblemsFromJson(List<Object?> json) => [
  for (final problem in json.cast<Map<String, dynamic>>())
    (sku: problem['sku'] as String, message: problem['message'] as String),
];

/// La carga no se hizo porque la entrada tiene problemas (p. ej. alguien dio
/// de baja un producto después de la vista previa). No se cargó nada.
class ReceiptRejected implements Exception {
  const ReceiptRejected(this.problems);

  final List<ReceiptProblem> problems;

  @override
  String toString() => 'ReceiptRejected($problems)';
}
