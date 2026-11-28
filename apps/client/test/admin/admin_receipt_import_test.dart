import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/inventory/inventory_providers.dart';
import 'package:neils/admin/inventory/movement.dart';
import 'package:neils/admin/inventory/receipt_file.dart';
import 'package:neils/admin/inventory/spreadsheet_picker.dart';
import 'package:neils/admin/products/admin_products_providers.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/features/admin/inventory/receipt_import_form.dart';
import 'package:neils/features/admin/shared/admin_table.dart';
import 'package:neils/session/staff_permission.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

const _rice = Product(
  id: 'arroz',
  name: 'Arroz extra 5 kg',
  sku: '1001',
  priceCents: 2490,
  stock: 30,
  category: groceries,
);
const _oil = Product(
  id: 'aceite',
  name: 'Aceite vegetal 1 L',
  sku: '1002',
  priceCents: 1090,
  stock: 5,
  category: groceries,
);

/// Importar una entrada de mercadería desde un Excel en Inventario: el
/// archivo, la vista previa con sus problemas y la carga de todo o nada.
void main() {
  useBundledFonts();

  late FakeInventoryRepository inventory;
  late FakeSpreadsheetPicker picker;
  late FakeReceiptFileReader reader;

  /// Dos filas buenas: 12 de arroz (fila 2) y 3 de aceite (fila 3).
  final goodFile = (
    rows: [
      (sku: '1001', quantity: 12, rows: [2]),
      (sku: '1002', quantity: 3, rows: [3]),
    ],
    problems: <RowProblem>[],
  );

  setUp(() {
    inventory = FakeInventoryRepository([_rice, _oil]);
    picker = FakeSpreadsheetPicker((name: 'guia.xlsx', bytes: const [1, 2]));
    reader = FakeReceiptFileReader(goodFile);
  });

  Future<void> pumpInventory(
    WidgetTester tester, {
    double width = 1280,
    Set<StaffPermission>? permissions,
    ThemePreference appearance = ThemePreference.light,
  }) => pumpPanel(
    tester,
    at: '/admin/inventario',
    width: width,
    permissions: permissions,
    overrides: [
      inventoryRepositoryProvider.overrideWithValue(inventory),
      adminProductsRepositoryProvider.overrideWithValue(
        FakeAdminProductsRepository([_rice, _oil]),
      ),
      spreadsheetPickerProvider.overrideWithValue(picker),
      receiptFileReaderProvider.overrideWithValue(reader),
      appearanceRepositoryProvider.overrideWithValue(
        MemoryAppearanceRepository(appearance),
      ),
    ],
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder load() => find.widgetWithText(FilledButton, 'Cargar entrada');

  Future<void> openAndPick(WidgetTester tester) async {
    await tapAndSettle(tester, find.text('Importar entrada'));
    await tapAndSettle(tester, find.text('Elegir archivo (.xlsx)'));
  }

  test('las filas de un código', () {
    expect(rowsLabel([7]), 'Fila 7');
    expect(rowsLabel([3, 8]), 'Filas 3 y 8');
    expect(rowsLabel([3, 7, 9]), 'Filas 3, 7 y 9');
  });

  testWidgets('sin inventory.adjust no se ve Importar entrada', (tester) async {
    await pumpInventory(tester, permissions: {StaffPermission.inventoryView});

    expect(find.text('Importar entrada'), findsNothing);
    expect(find.text('Registrar movimiento'), findsNothing);
  });

  testWidgets('elige el archivo y muestra la vista previa', (tester) async {
    await pumpInventory(tester);

    await openAndPick(tester);

    expect(reader.fileNames, ['guia.xlsx']);
    expect(inventory.previews.single, [
      (sku: '1001', quantity: 12),
      (sku: '1002', quantity: 3),
    ]);
    expect(find.text('guia.xlsx'), findsOneWidget);
    expect(find.text('2 productos · 15 unidades'), findsOneWidget);
    expect(find.text('Arroz extra 5 kg'), findsOneWidget);
    expect(find.text('Aceite vegetal 1 L'), findsOneWidget);
    expect(find.text('+12'), findsOneWidget);
    expect(find.text('30 → 42'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('5 → 8'), findsOneWidget);
    expect(tester.widget<FilledButton>(load()).onPressed, isNotNull);
    // Elegir y revisar no cambia el stock.
    expect(inventory.stock['arroz'], 30);
  });

  testWidgets('un código repetido dice de qué filas sale', (tester) async {
    reader = FakeReceiptFileReader((
      rows: [
        (sku: '1001', quantity: 15, rows: [2, 5]),
        (sku: '1002', quantity: 3, rows: [3]),
      ],
      problems: const <RowProblem>[],
    ));
    await pumpInventory(tester);

    await openAndPick(tester);

    expect(find.text('1001 · Filas 2 y 5'), findsOneWidget);
    // Un código de una sola fila, solo con su código.
    expect(find.text('1002'), findsOneWidget);
    expect(find.text('+15'), findsOneWidget);
  });

  testWidgets('los problemas van primero, con su fila, y no deja cargar', (
    tester,
  ) async {
    reader = FakeReceiptFileReader((
      rows: [
        (sku: '1001', quantity: 12, rows: [2]),
        (sku: '9999', quantity: 2, rows: [7]),
      ],
      problems: [
        (
          row: 4,
          message: 'La cantidad tiene que ser un número entero mayor que 0',
        ),
      ],
    ));
    await pumpInventory(tester);

    await openAndPick(tester);

    final quantity = find.text(
      'Fila 4: La cantidad tiene que ser un número entero mayor que 0',
    );
    final missing = find.text('Fila 7: No hay un producto con el código 9999');
    expect(quantity, findsOneWidget);
    expect(missing, findsOneWidget);
    // Primero los problemas (por su fila) y después las líneas.
    expect(
      tester.getTopLeft(quantity).dy,
      lessThan(tester.getTopLeft(missing).dy),
    );
    expect(
      tester.getTopLeft(missing).dy,
      lessThan(tester.getTopLeft(find.text('Arroz extra 5 kg')).dy),
    );
    expect(find.text('Corrige el archivo y vuelve a elegirlo'), findsOneWidget);
    expect(tester.widget<FilledButton>(load()).onPressed, isNull);
  });

  testWidgets('un archivo que no se puede leer lo dice', (tester) async {
    reader = FakeReceiptFileReader(
      const ReceiptFileError(
        'No encontramos las columnas Código y Cantidad en la primera hoja',
      ),
    );
    await pumpInventory(tester);

    await openAndPick(tester);

    expect(
      find.text(
        'No encontramos las columnas Código y Cantidad en la primera hoja',
      ),
      findsOneWidget,
    );
    expect(inventory.previews, isEmpty);
    expect(tester.widget<FilledButton>(load()).onPressed, isNull);
  });

  testWidgets('cargar carga una vez, cierra y avisa', (tester) async {
    await pumpInventory(tester);
    await openAndPick(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Referencia (opcional)'),
      ' Guía 001-2345 ',
    );

    // El segundo toque llega mientras la primera carga sigue en camino.
    inventory.receiveGate = Completer<void>();
    await tester.ensureVisible(load());
    await tester.tap(load());
    await tester.tap(load(), warnIfMissed: false);
    await tester.pump();
    inventory.receiveGate!.complete();
    await tester.pumpAndSettle();

    expect(inventory.receipts, hasLength(1));
    expect(inventory.receipts.single.reference, 'Guía 001-2345');
    expect(inventory.receipts.single.items, [
      (sku: '1001', quantity: 12),
      (sku: '1002', quantity: 3),
    ]);
    expect(inventory.stock['arroz'], 42);
    expect(find.text('Cargar entrada'), findsNothing);
    expect(
      find.text('Cargaste la entrada: 2 productos, 15 unidades'),
      findsOneWidget,
    );
    // El historial se recarga con las entradas nuevas.
    expect(
      find.descendant(
        of: find.byType(AdminTable<Movement>),
        matching: find.text('Entrada de mercadería · Guía 001-2345'),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('mientras carga no se cierra: termina y avisa', (tester) async {
    await pumpInventory(tester);
    await openAndPick(tester);

    inventory.receiveGate = Completer<void>();
    await tester.ensureVisible(load());
    await tester.tap(load());
    await tester.pump();
    // Ni con la X ni tocando fuera del diálogo.
    await tester.tap(find.byType(CloseButton));
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(4, 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ReceiptImportForm), findsOneWidget);

    inventory.receiveGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptImportForm), findsNothing);
    expect(
      find.text('Cargaste la entrada: 2 productos, 15 unidades'),
      findsOneWidget,
    );
  });

  testWidgets(
    'si la carga falla por un problema nuevo, lo muestra y no cierra',
    (tester) async {
      await pumpInventory(tester);
      await openAndPick(tester);

      // Alguien da de baja el aceite después de la vista previa.
      inventory.retiredSkus.add('1002');
      await tapAndSettle(tester, load());

      expect(inventory.receipts, isEmpty);
      expect(inventory.stock['arroz'], 30);
      expect(
        find.text('Fila 3: El producto 1002 está dado de baja'),
        findsOneWidget,
      );
      expect(
        find.text('Corrige el archivo y vuelve a elegirlo'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(load()).onPressed, isNull);
    },
  );

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    reader = FakeReceiptFileReader((
      rows: [
        (sku: '1001', quantity: 1200, rows: [2, 9, 15]),
        (sku: '9999', quantity: 2, rows: [7]),
      ],
      problems: const <RowProblem>[],
    ));
    await pumpInventory(tester, width: 320, appearance: ThemePreference.dark);

    await openAndPick(tester);

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('30 → 1230'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('Fila 7: No hay un producto con el código 9999'),
      findsOneWidget,
    );
  });
}
