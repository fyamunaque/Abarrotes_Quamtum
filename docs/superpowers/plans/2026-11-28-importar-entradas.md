# Importar entradas de mercadería desde Excel: plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** En Inventario, subir el `.xlsx` de una entrada de mercadería (código y cantidad), ver la vista previa y cargar todas las entradas de una vez, o ninguna.

**Architecture:** La app lee el Excel (paquete `excel`) y junta las filas por código; el servidor (dominio `inventory`) valida los códigos contra el catálogo en una vista previa sin cambios (`dryRun`) y, al confirmar, registra un movimiento `incoming` por producto en una sola transacción con `InventoryService.record`. Elegir el archivo va detrás de una interfaz (`file_picker`), como `PhotoPicker`.

**Tech Stack:** Serverpod 4 (Dart) con PostgreSQL; Flutter con Riverpod; `excel` 4.0.6 y `file_picker` 13.3.3.

**Spec:** `docs/superpowers/specs/2026-11-28-importar-entradas-design.md`

## Global Constraints

- Rama `feature/importar-inventario`, sobre `feature/portada-nueva`; un PR. Sin migraciones.
- Textos de la UI en español; colores y tipografía solo desde `lib/theme/` (`context.palette`).
- Rutas con `InputReader`, protegidas con `guards.require(Permission.inventoryAdjust, …)` y su fila en `test/unit/auth/route_permissions_test.dart`.
- Firebase, HTTP y archivos solo detrás de repositorios o interfaces con provider; los tests usan versiones falsas en `test/fakes.dart`.
- Paquetes: `file_picker: 13.3.3` y `excel: 4.0.6` (versión exacta). Descargarlos pide permiso a la persona (nombre, origen pub.dev y tamaño) antes de `flutter pub add`.
- Todo o nada: si una fila tiene un problema, no se carga nada.
- Topes: 500 productos distintos y 5 MB por archivo; referencia de hasta 80 caracteres; SKU de hasta 50.
- Commits: Conventional Commits en español, terminando con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Comandos: servidor desde `apps/server/abarrotes_server` con `export PATH=/c/Users/aligh/develop/flutter/bin:$PATH && dart test <archivo>` y `dart analyze --fatal-infos lib test`; app desde `apps/client` con `node <run-each2> . <archivos>` y `/c/Users/aligh/develop/flutter/bin/flutter.bat analyze --no-pub lib test`, donde `<run-each2>` es `/c/Users/aligh/AppData/Local/Temp/claude/b7502ebd88b9922a/1e17fdf1-c78b-4060-8912-0b8d7268eaa3/scratchpad/run-each2.js`.

**Cambio respecto de la spec (decidido al planificar):** la ruta no recibe los números de fila (`rows`). La app ya los conoce por cada código y arma "Fila 7: …" con el `sku` de cada problema que devuelve el servidor. La API queda más chica y el mensaje es el mismo.

## Review Focus

1. **Un SKU con ceros adelante** (`0012`) en una celda de texto conserva los ceros; un número `12` se lee `"12"`, sin `.0`. Test en la Task 2.
2. **La guía con un título arriba** ("Guía de remisión N.º …" en la fila 1 y los títulos de columna en la 4) encuentra la fila de títulos y numera bien las filas. Test en la Task 2.
3. **Un producto dado de baja entre la vista previa y la carga:** la carga responde 400 con el problema y no cambia nada. Test en la Task 1.
4. **Cantidades de Excel:** `12.0` es 12; `12.5`, `0`, `-3` y `"doce"` son problemas de su fila. Test en la Task 2.
5. **Tocar "Cargar entrada" dos veces seguidas:** se carga una sola vez. Test en la Task 3.

---

### Task 1: La entrada en el servidor

**Files:**
- Create: `apps/server/abarrotes_server/lib/src/inventory/receipts.dart`
- Modify: `apps/server/abarrotes_server/lib/src/inventory/inventory_routes.dart` (la ruta `POST /inventory/receipts`, dentro de `inventoryRoutes`, con `Receipts(inventory)` armado ahí: `server.dart` no cambia)
- Modify: `apps/server/abarrotes_server/test/unit/auth/route_permissions_test.dart`, `apps/server/README.md` (la fila de la ruta)
- Test: `apps/server/abarrotes_server/test/integration/inventory_receipts_test.dart`

**Interfaces:**
- Consumes: `InventoryService.record(session, MovementInput, {required User by, Transaction? transaction})`.
- Produces:
  - `typedef ReceiptItem = ({String sku, int quantity});`
  - `typedef ReceiptLine = ({Product product, int quantity, int newStock});`
  - `typedef ReceiptProblem = ({String sku, String message});`
  - `typedef ReceiptCheck = ({List<ReceiptLine> lines, List<ReceiptProblem> problems});`
  - `class Receipts { const Receipts(InventoryService inventory); Future<ReceiptCheck> check(Session session, List<ReceiptItem> items); Future<List<ReceiptLine>> receive(Session session, List<ReceiptItem> items, {String? reference, required User by}); }`
  - `String receiptReason(String? reference)`: `'Entrada de mercadería'` o `'Entrada de mercadería · $reference'`.
  - JSON de la ruta: `{"items": [{"sku", "productId", "name", "quantity", "currentStock", "newStock"}], "problems": [{"sku", "message"}]}`. Con `dryRun: true`, 200; con `dryRun: false`, 201 (los ítems como quedaron); con problemas al cargar, `ApiException(400, 'La entrada tiene problemas: corrige el archivo y vuelve a cargarla', details: {'problems': […]})`.

- [ ] **Step 1: Write the failing tests** en `inventory_receipts_test.dart` (con el patrón de `inventory_routes_test.dart`: `withServerpod`, `serveRoutes`, `testGuards`; productos con SKU `1001` "Arroz" stock 30, `1002` "Aceite" stock 5, `1003` "Sal" dado de baja):
  - `'la vista previa dice qué producto es cada código y no cambia nada'`: `dryRun: true` con `1001×12` y `1002×3` → 200; `items[0]` con `name` "Arroz", `currentStock` 30, `newStock` 42; `problems` vacío; el stock sigue en 30 y 5; ningún `InventoryMovement`.
  - `'la vista previa lista los problemas'`: `9999×2` → problema `'No hay un producto con el código 9999'`; `1003×1` → `'El producto 1003 está dado de baja'`; los ítems buenos siguen en `items`.
  - `'cargar suma el stock y deja un movimiento por producto'`: `dryRun: false`, `reference` "Guía 001-2345" → 201; stock 42 y 8; dos movimientos `incoming` con `reason` `'Entrada de mercadería · Guía 001-2345'` y el usuario que cargó. Sin `reference`, `reason` es `'Entrada de mercadería'`.
  - `'con un problema no carga nada'`: `1001×12` y `9999×2` con `dryRun: false` → 400; `body['problems']` trae el de 9999; el stock de 1001 sigue en 30; ningún movimiento.
  - `'un producto dado de baja después de la vista previa no se carga'` (Review Focus 3): vista previa limpia de `1002×3`; se da de baja 1002; la carga → 400 con `'El producto 1002 está dado de baja'`; stock sin cambio.
  - `'los datos inválidos son 400'`: `items` vacío; 501 ítems; `quantity` 0; un `sku` repetido (`'items repite el código 1001'`); `reference` de 81 caracteres.
  - Fila en `route_permissions_test.dart`: `'POST /inventory/receipts': 'inventory.adjust'`.

- [ ] **Step 2: Run** `dart test test/integration/inventory_receipts_test.dart`. Expected: FAIL (no compila: no existe `receipts.dart`).

- [ ] **Step 3: Implement** `receipts.dart` y la ruta. `check` busca los productos por `sku.inSet(...)`; `receive` abre una transacción, busca los productos con `lockMode: LockMode.forUpdate` y `orderBy` por id (así dos cargas no se traban), vuelve a validar y, sin problemas, llama a `record` con `MovementType.incoming` y `receiptReason(reference)` por cada ítem dentro de esa transacción. La ruta lee `{reference?, items, dryRun}` con `InputReader` (`objects('items', allowed: {'sku', 'quantity'}, min: 1, max: 500)`, `text('sku', maxLength: 50)`, `integer('quantity', min: 1)`, `text('reference', maxLength: 80, required: false, nullable: true)`, `boolean('dryRun')`) y rechaza un SKU repetido con `body.reject`.

- [ ] **Step 4: Run** el test y `dart test test/unit/auth/route_permissions_test.dart test/integration/inventory_routes_test.dart`; `dart analyze --fatal-infos lib test`. Expected: PASS y sin problemas.

- [ ] **Step 5: Commit** `feat(server): cargar una entrada de mercadería de una vez` (con la fila del README del servidor).

### Task 2: Leer el Excel en la app

**Files:**
- Modify: `apps/client/pubspec.yaml` (`excel: 4.0.6`, `file_picker: 13.3.3`; antes de `flutter pub add`, pedir permiso con nombre, origen y tamaño)
- Create: `apps/client/lib/admin/inventory/receipt_file.dart` (leer el libro), `apps/client/lib/admin/inventory/spreadsheet_picker.dart` (elegir el archivo)
- Test: `apps/client/test/admin/receipt_file_test.dart`

**Interfaces:**
- Produces:
  - `typedef ReceiptRow = ({String sku, int quantity, List<int> rows});` (un código, la suma de sus filas y en qué filas de Excel aparece, numeradas desde 1 como en Excel)
  - `typedef RowProblem = ({int row, String message});`
  - `typedef ReceiptParse = ({List<ReceiptRow> rows, List<RowProblem> problems});`
  - `class ReceiptFileError implements Exception { const ReceiptFileError(this.message); final String message; }`
  - `abstract interface class ReceiptFileReader { ReceiptParse read(List<int> bytes, {required String fileName}); }` (lanza `ReceiptFileError`)
  - `class ExcelReceiptFileReader implements ReceiptFileReader` y `final receiptFileReaderProvider = Provider<ReceiptFileReader>((ref) => const ExcelReceiptFileReader());`
  - `typedef PickedSpreadsheet = ({String name, List<int> bytes});`
  - `abstract interface class SpreadsheetPicker { Future<PickedSpreadsheet?> pick(); }`, `class FilePickerSpreadsheetPicker implements SpreadsheetPicker` (`FileType.custom`, `allowedExtensions: ['xlsx']`, `withData: true`; null si se cancela) y `final spreadsheetPickerProvider = Provider<SpreadsheetPicker>(…)`.
  - Textos fijos de `ReceiptFileError`: `'Guarda el archivo como Excel (.xlsx) y vuelve a subirlo'` (otra extensión, p. ej. `.xls` o `.csv`); `'No pudimos leer el archivo: guárdalo como Excel (.xlsx) y vuelve a subirlo'` (no se puede abrir); `'No encontramos las columnas Código y Cantidad en la primera hoja'`; `'El archivo pasa de 5 MB'`; `'El archivo trae más de 500 productos: divídelo en partes'`; `'El archivo no tiene filas con productos'`.
  - Textos fijos de `RowProblem`: `'Falta el código'`; `'La cantidad tiene que ser un número entero mayor que 0'`.
  - Los títulos se comparan en minúsculas, sin tildes, espacios ni puntos: código ∈ {`codigo`, `cod`, `sku`}; cantidad ∈ {`cantidad`, `cant`, `unidades`}.

- [ ] **Step 1: Pedir permiso** para descargar `excel` 4.0.6 y `file_picker` 13.3.3 de pub.dev (con su tamaño, de `https://pub.dev/api/packages/<nombre>`), y con el sí: `flutter pub add excel:4.0.6 file_picker:13.3.3`.
- [ ] **Step 2: Write the failing tests** en `receipt_file_test.dart`, armando los libros en memoria con `Excel.createExcel()` y `encode()`:
  - `'lee código y cantidad por sus títulos'`: títulos `Código | Descripción | Cantidad` en la fila 1, dos filas → `rows` `[(sku: '1001', quantity: 12, rows: [2]), (sku: '1002', quantity: 3, rows: [3])]`.
  - `'encuentra los títulos debajo de un encabezado'` (Review Focus 2): "Guía de remisión N.º 001-2345" en la fila 1, `SKU | Cant.` en la fila 4 → la primera fila de datos es la 5.
  - `'títulos con tildes, mayúsculas y puntos'`: `CÓDIGO` y `Unidades`.
  - `'el código numérico va sin .0 y el de texto conserva sus ceros'` (Review Focus 1): número `1001` → `'1001'`; texto `'0012'` → `'0012'`.
  - `'las cantidades de Excel'` (Review Focus 4): `12.0` → 12; `12.5`, `0`, `-3` y `'doce'` → un `RowProblem` de su fila con el texto fijo.
  - `'salta las filas vacías y suma los códigos repetidos'`: `1001` en las filas 2 y 5 → `(sku: '1001', quantity: 15, rows: [2, 5])`.
  - `'falta el código'`: una fila con cantidad y sin código → problema `'Falta el código'`.
  - `'sin las columnas, un .xls, un archivo roto, vacío, más de 5 MB o de 500 productos'`: cada uno lanza `ReceiptFileError` con su texto fijo.
- [ ] **Step 3: Run** `node <run-each2> . test/admin/receipt_file_test.dart`. Expected: FAIL (no compila).
- [ ] **Step 4: Implement** `receipt_file.dart` y `spreadsheet_picker.dart`.
- [ ] **Step 5: Run** el test y el análisis. Expected: PASS y sin problemas.
- [ ] **Step 6: Commit** `feat(client): leer la entrada de mercadería de un Excel`.

### Task 3: Importar la entrada en el panel

**Files:**
- Create: `apps/client/lib/admin/inventory/receipt.dart` (los modelos de la vista previa), `apps/client/lib/features/admin/inventory/receipt_import_form.dart`
- Modify: `apps/client/lib/admin/inventory/inventory_repository.dart` (y `HttpInventoryRepository`), `apps/client/lib/admin/inventory/inventory_providers.dart`, `apps/client/lib/features/admin/inventory/admin_inventory_screen.dart`, `apps/client/test/fakes.dart`, `apps/client/README.md` (la fila de Inventario)
- Test: `apps/client/test/admin/admin_receipt_import_test.dart`, `apps/client/test/admin/admin_repositories_test.dart` (lo que manda el repositorio)

**Interfaces:**
- Consumes: Task 1 (la ruta y su JSON) y Task 2 (`ReceiptFileReader`, `SpreadsheetPicker` y sus providers).
- Produces:
  - `class ReceiptPreviewLine { sku, productId, name, quantity, currentStock, newStock; fromJson }` y `typedef ReceiptProblem = ({String sku, String message});`
  - `class ReceiptPreview { List<ReceiptPreviewLine> lines; List<ReceiptProblem> problems; fromJson }`
  - `class ReceiptRejected implements Exception { final List<ReceiptProblem> problems; }` (el 400 con `details.problems` al cargar)
  - En `InventoryRepository`: `Future<ReceiptPreview> previewReceipt(List<({String sku, int quantity})> items)` y `Future<ReceiptPreview> receive(List<({String sku, int quantity})> items, {String? reference})`.
  - En `MovementsNotifier`: `Future<ReceiptPreview> receive(…)` que carga, vuelve a la página 1 e invalida `lowStockProvider` y `expiringProvider`.
  - `String rowsLabel(List<int> rows)`: `'Fila 7'`, `'Filas 3 y 8'`, `'Filas 3, 7 y 9'`.
  - `FakeInventoryRepository` suma `previewReceipt` y `receive` con las reglas del servidor (sobre sus productos por SKU; `receive` lanza `ReceiptRejected`), y anota `receipts` (cada carga con su referencia). `FakeSpreadsheetPicker(PickedSpreadsheet?)` y `FakeReceiptFileReader(ReceiptParse | ReceiptFileError)`.
- Textos fijos (spec): el botón **"Importar entrada"** (junto a "Registrar movimiento", solo con `inventory.adjust`); el formulario con título "Importar entrada", "Elegir archivo (.xlsx)", "Referencia (opcional)"; el resumen `'42 productos · 380 unidades'`; cada línea con `'+12'` y `'30 → 42'`; los problemas primero, `'Fila 7: No hay un producto con el código 9999'` (los de la app y los del servidor, por sus filas); con problemas, la nota `'Corrige el archivo y vuelve a elegirlo'` y "Cargar entrada" desactivado; al cargar, cierra y avisa `'Cargaste la entrada: 42 productos, 380 unidades'`.

- [ ] **Step 1: Write the failing tests** en `admin_receipt_import_test.dart` (con `pumpPanel` en `/admin/inventario`, como `admin_inventory_test.dart`):
  - `'sin inventory.adjust no se ve Importar entrada'`.
  - `'elige el archivo y muestra la vista previa'`: dos filas buenas → el resumen, los nombres, `'+12'` y `'30 → 42'`.
  - `'los problemas van primero, con su fila, y no deja cargar'`: un problema de la app (fila 4, cantidad) y uno del servidor (código 9999 de la fila 7) → los dos textos; "Cargar entrada" desactivado; la nota.
  - `'un archivo que no se puede leer lo dice'`: `ReceiptFileError` → su texto en el formulario.
  - `'cargar carga una vez, cierra y avisa'` (Review Focus 5): dos toques seguidos → `receipts` tiene una sola carga, con la referencia escrita; el aviso; el historial se recarga.
  - `'si la carga falla por un problema nuevo, lo muestra y no cierra'`: el fake lanza `ReceiptRejected` → el problema con su fila.
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
  - En `admin_repositories_test.dart`: `previewReceipt` y `receive` mandan `POST /inventory/receipts` con `{items, dryRun}` y `reference`, y el 400 con `details.problems` llega como `ReceiptRejected`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_receipt_import_test.dart test/admin/admin_repositories_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** los modelos, el repositorio, el notifier, el formulario (`showAdminForm`, con un estado de ocupado que ignora el segundo toque) y el botón.
- [ ] **Step 4: Run** el test, `test/admin/admin_inventory_test.dart` y el análisis. Expected: PASS y sin problemas.
- [ ] **Step 5: Commit** `feat(client): importar la entrada de mercadería en Inventario` (con la fila del README de la app).

### Task 4: Cierre del PR

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: El archivo de ejemplo:** `apps/client/tool/demo_receipt_test.dart` (como `tool/brand_assets_test.dart`) arma con `excel` `docs/demo/entrada-de-ejemplo.xlsx`: un encabezado "Guía de remisión N.º 001-2345", los títulos `Código | Descripción | Cantidad` y 5 productos con SKU del seed (`apps/server/abarrotes_server/lib/src/dev/dev_seed.dart`). Correrlo con `flutter test tool/demo_receipt_test.dart`.
- [ ] **Step 3: Capturas temporales** (`test_capturas/`, fuera de git), claro y oscuro, teléfono y escritorio: el formulario con la vista previa limpia y con problemas. Revisarlas.
- [ ] **Step 4: Commit** `docs: importar entradas desde Excel` (`docs/ARQUITECTURA_Y_ROADMAP.md`: la ruta en `inventory` y el panel; `docs/DEMO.md`: cargar el archivo de ejemplo; el `.xlsx` de ejemplo).
