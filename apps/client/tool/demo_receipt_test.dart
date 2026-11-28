// Genera el Excel de ejemplo para la demo de "Importar entrada"
// (docs/demo/entrada-de-ejemplo.xlsx): una guía de remisión con cinco
// productos del catálogo de ejemplo (bin/seed_dev.dart). Desde apps/client:
//
//   flutter test tool/demo_receipt_test.dart
//
// Escribe el archivo y después lo lee con el mismo lector de la app.
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/inventory/receipt_file.dart';

const _output = '../../docs/demo/entrada-de-ejemplo.xlsx';

/// SKU, descripción y cantidad: productos de dev_seed.dart (el azúcar está
/// sin stock, así la vista previa muestra "0 → 30").
const _lines = [
  ('ARR-5KG', 'Arroz extra 5 kg', 12),
  ('ACE-1L', 'Aceite vegetal 1 L', 24),
  ('AZU-1KG', 'Azúcar rubia 1 kg', 30),
  ('FID-500', 'Fideos spaghetti 500 g', 48),
  ('YOG-1L', 'Yogurt de fresa 1 L', 12),
];

void main() {
  test('genera la entrada de ejemplo', () {
    final excel = Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet()!];
    void row(int index, List<CellValue> cells) {
      for (final (column, cell) in cells.indexed) {
        sheet.updateCell(
          CellIndex.indexByColumnRow(columnIndex: column, rowIndex: index),
          cell,
        );
      }
    }

    // Un encabezado como el de una guía real, antes de los títulos.
    row(0, [TextCellValue('Guía de remisión N.º 001-2345')]);
    row(1, [TextCellValue('Proveedor: Distribuidora de ejemplo')]);
    row(3, [
      TextCellValue('Código'),
      TextCellValue('Descripción'),
      TextCellValue('Cantidad'),
    ]);
    for (final (i, (sku, description, quantity)) in _lines.indexed) {
      row(4 + i, [
        TextCellValue(sku),
        TextCellValue(description),
        IntCellValue(quantity),
      ]);
    }
    final file = File(_output)..createSync(recursive: true);
    file.writeAsBytesSync(excel.encode()!);

    final parse = const ExcelReceiptFileReader().read(
      file.readAsBytesSync(),
      fileName: 'entrada-de-ejemplo.xlsx',
    );
    expect(parse.problems, isEmpty);
    expect([for (final r in parse.rows) (r.sku, r.quantity, r.rows.single)], [
      for (final (i, (sku, _, quantity)) in _lines.indexed)
        (sku, quantity, 5 + i),
    ]);
  });
}
