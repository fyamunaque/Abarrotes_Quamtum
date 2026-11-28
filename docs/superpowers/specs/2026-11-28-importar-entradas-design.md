# Importar entradas de mercadería desde Excel: diseño

## Qué se busca

Cuando llega mercadería del proveedor, hoy se registra en **Inventario** un movimiento por producto:
el producto, "Entrada" y la cantidad. Con una guía de 40 productos son 40 formularios. La idea es
subir el Excel de la entrada (el código de cada producto y la cantidad que llegó) y que el sistema
cargue todas las entradas de una vez, después de mostrar qué va a cargar.

**Para quién:** el personal con el permiso `inventory.adjust` (quien hoy registra movimientos).

**Cómo se ve el éxito:** subir el archivo, revisar la vista previa y cargar la entrada completa
en un paso; el stock y el historial quedan como si se hubieran registrado una por una.

## Decisiones (de la conversación)

- **Qué se importa:** las entradas de mercadería del proveedor: cada fila es un código y una
  cantidad que **se suma** al stock (un movimiento `incoming` por producto).
- **El código es el SKU** del catálogo. Si un proveedor usa códigos propios, una tabla de
  equivalencias queda fuera de este trabajo.
- **Todo o nada:** si una fila tiene un problema, no se carga nada; la vista previa lo marca con su
  número de fila. Así, al subir el archivo corregido no se duplica lo que ya hubiera entrado.
- **La app lee el Excel y el servidor valida y carga** (enfoque A, ver "Enfoques").

## Objetivos, no objetivos y lo que lo haría un fracaso

- **Objetivos:** leer un `.xlsx`; mostrar qué producto es cada código, cuánto llega, el stock de
  hoy y cómo queda; cargar todo en una sola transacción; dejar cada entrada en el historial como
  hoy, con una referencia común.
- **No objetivos:** salidas, ajustes o conteos desde Excel; crear productos que no existen; códigos
  del proveedor distintos del SKU; fechas de vencimiento o costos por fila; exportar a Excel; una
  plantilla para descargar.
- **Sería un fracaso** que una carga quedara a medias (unas filas sí y otras no), que una fila se
  asignara a un producto equivocado, o que el stock cambiara sin que la persona confirme la vista
  previa.

## Enfoques

| | Cómo | A favor | En contra |
|---|---|---|---|
| **A (elegido)** | La app lee el `.xlsx`, manda las filas al servidor en modo de prueba para la vista previa y, al confirmar, otra vez para cargar. | Sigue el patrón del proyecto (rutas con JSON y `InputReader`); vista previa rápida; la regla de todo o nada vive en el servidor. | La app suma el paquete que lee Excel. |
| B | Se sube el archivo; el servidor lo lee y devuelve la vista previa; para cargar se vuelve a mandar. | Un solo lugar que entiende Excel. | Una ruta que recibe archivos y el doble de envío; ninguna ruta de inventario trabaja con archivos. |
| (descartado) | La app manda cada fila con la ruta de hoy (`POST /inventory/movements`). | Sin cambios en el servidor. | No es todo o nada: una fila que falla deja las anteriores cargadas. |

## El archivo

- **Formato:** `.xlsx` (Excel moderno). Un `.xls` (Excel 97-2003) o un `.csv` dicen "Guarda el
  archivo como Excel (.xlsx) y vuelve a subirlo".
- **La hoja:** la primera del libro.
- **Las columnas:** se buscan por su título en las primeras 10 filas, sin importar mayúsculas,
  tildes ni espacios: el código es "Código", "Codigo", "Cód." o "SKU"; la cantidad, "Cantidad",
  "Cant." o "Unidades". La fila donde aparecen los dos es la de títulos; los datos empiezan debajo.
  Si no se encuentran, el mensaje lo dice: "No encontramos las columnas Código y Cantidad en la
  primera hoja".
- **Las filas:** las vacías (sin código ni cantidad) se saltan. El código se toma como texto, sin
  espacios a los lados (un número como `1001` se lee `"1001"`, sin `.0`).
- **La cantidad:** un entero mayor que 0. Vacía, en cero, negativa, con decimales o con texto es un
  problema de esa fila. Excel guarda los números como decimales: `12.0` cuenta como 12; `12.5` es
  un problema.
- **El código** se compara exacto con el SKU, sin espacios a los lados (los SKU de la tienda son
  números como `1001`). Las demás columnas del archivo (descripción, precio, lote) se ignoran.
- **El mismo código dos veces:** se suman en una sola entrada, y la vista previa dice de qué filas
  sale.
- **Tope:** hasta 500 productos distintos por archivo y 5 MB. Más, el mensaje lo dice y no se lee.

## La ruta del servidor

`POST /inventory/receipts`, con `inventory.adjust`, dentro del dominio `inventory`:

```json
{
  "reference": "Guía 001-2345",
  "items": [{"sku": "1001", "quantity": 12, "rows": [2]}],
  "dryRun": true
}
```

- `items`: de 1 a 500, cada `sku` una vez (la app ya los juntó); `rows`, las filas del Excel de
  donde sale (para los mensajes).
- `reference`: opcional, hasta 80 caracteres.
- Con `dryRun: true` no cambia nada y responde 200 con cada ítem resuelto y los problemas:

```json
{
  "items": [{"sku": "1001", "rows": [2], "productId": "…", "name": "Arroz extra 5 kg",
             "quantity": 12, "currentStock": 30, "newStock": 42}],
  "problems": [{"rows": [7], "sku": "9999", "message": "No hay un producto con el código 9999"}]
}
```

- Con `dryRun: false` y sin problemas: en **una transacción**, bloquea los productos (siempre en el
  mismo orden, por id, para no trabarse con otra carga) y registra un movimiento `incoming` por
  ítem, con el motivo "Entrada de mercadería" o "Entrada de mercadería · Guía 001-2345". Responde
  201 con los ítems como quedaron. Con algún problema, 400 con la misma lista de problemas y sin
  cambiar nada: la validación se repite al cargar, porque entre la vista previa y la carga alguien
  pudo dar de baja un producto.
- **Problemas de una fila:** el código no existe; el producto está dado de baja; la cantidad no es
  un entero mayor que 0 (la app ya lo revisa; el servidor también).
- Los movimientos quedan con quien cargó (`user`), como los manuales, y entran en el historial con
  el origen "manual".
- Fila en `test/unit/auth/route_permissions_test.dart` y en el README del servidor.

## La app

- **Inventario:** junto a "Registrar movimiento", el botón **"Importar entrada"** (con
  `inventory.adjust`; sin el permiso, no se ve).
- **El paso a paso,** en un formulario del panel (diálogo en escritorio, pantalla en el teléfono):
  1. "Elegir archivo (.xlsx)". La app lo lee; si no encuentra las columnas o el archivo no sirve,
     lo dice ahí.
  2. "Referencia (opcional)": la guía o la factura del proveedor.
  3. **La vista previa** (el modo de prueba del servidor): una línea por producto con el código,
     el nombre, "+12" y "30 → 42". Arriba, el resumen: "42 productos · 380 unidades". Los problemas
     van primero, en rojo, con su fila: "Fila 7: No hay un producto con el código 9999". Con
     problemas, "Cargar entrada" queda desactivado y una nota dice "Corrige el archivo y vuelve a
     elegirlo".
  4. "Cargar entrada": carga, cierra y avisa "Cargaste la entrada: 42 productos, 380 unidades". La
     tabla de movimientos y las alertas de stock se recargan.
- **Leer el Excel:** detrás de una interfaz (`ReceiptFileReader`) que devuelve las filas o el
  motivo por el que no se pudo leer, para probar la pantalla sin archivos; las reglas de "El
  archivo" se prueban con libros armados en memoria.
- **Elegir el archivo:** detrás de una interfaz (`SpreadsheetPicker`), como `PhotoPicker`, con una
  versión falsa en los tests.
- Colores y textos como el resto del panel; en oscuro, a 320 px y con el texto al 130 %.

## Paquetes nuevos

- **`file_picker`** para elegir el `.xlsx` (Android y web; `image_picker` solo abre fotos).
- **`excel`** para leer el `.xlsx` (Dart puro, sirve en Android y en la web).
- Se agregan al `pubspec.yaml` de la app; las versiones exactas las fija el plan. Descargarlos
  (`flutter pub get`) se confirma antes.

## Errores y casos límite

- El archivo no es un `.xlsx` válido, está protegido con contraseña o vacío: "No pudimos leer el
  archivo: guárdalo como Excel (.xlsx) y vuelve a subirlo".
- Una carga que falla en el servidor (p. ej. un producto dado de baja después de la vista previa):
  el formulario muestra los problemas nuevos y no se cargó nada.
- Dos personas cargando a la vez: la transacción y el bloqueo por producto las ordenan; el stock
  de cada producto suma las dos.
- Sin conexión al cargar: el error de siempre; como es una sola transacción, o entró todo o nada.
- Subir dos veces la misma guía: no se detecta (queda fuera de este trabajo). La vista previa y
  la referencia en el historial ayudan a notarlo.

## Tests

- **Servidor:** la vista previa no cambia nada; cargar suma el stock y deja un movimiento por
  producto con el motivo y la referencia; un código que no existe, un producto dado de baja o una
  cantidad inválida dan 400 sin cambiar nada (todo o nada); el tope de 500; el permiso.
- **App:** leer el libro (los títulos en otra fila, con tildes y mayúsculas, el código numérico sin
  `.0`, las filas vacías, los repetidos sumados, las cantidades inválidas, sin columnas, un `.xls`);
  la vista previa con y sin problemas; cargar y el aviso; sin permiso no se ve el botón; en oscuro,
  a 320 px y con el texto al 130 %.

## Entrega

Un PR, `feature/importar-inventario`, encima de la cadena (sobre `feature/portada-nueva`), con la
documentación (`docs/ARQUITECTURA_Y_ROADMAP.md`, los README del servidor y de la app y
`docs/DEMO.md`, con un archivo de ejemplo para la demo). Sin migraciones: usa las tablas de hoy.

## Decisiones de quien diseñó (para revisar)

No salieron de la conversación; son propuestas con su motivo:

- **Solo `.xlsx`:** es lo que manda el proveedor; `.xls` y `.csv` piden guardarlo como `.xlsx`.
- **Los títulos de las columnas** se buscan con sinónimos ("Código", "SKU", "Cantidad",
  "Unidades"…) en las primeras 10 filas, porque las guías suelen traer un encabezado antes.
- **Topes:** 500 productos y 5 MB por archivo: una guía real queda muy por debajo, y evita que un
  archivo equivocado (un catálogo entero) se cargue.
- **Un producto dado de baja es un problema:** recibir mercadería de algo dado de baja suele ser un
  error de código; si es a propósito, se reactiva antes.
- **El mismo código en dos filas se suma:** las guías a veces parten un producto en dos líneas.
- **La referencia** (hasta 80 caracteres) va en el motivo de cada movimiento: "Entrada de
  mercadería · Guía 001-2345", para encontrar la entrada en el historial.

## Lo que decide quien construye

- Los nombres internos de las clases y archivos, dentro de `inventory/` (servidor) y
  `features/admin/inventory/` y `admin/inventory/` (app).
- El diseño exacto de la vista previa, dentro de lo descrito arriba.
