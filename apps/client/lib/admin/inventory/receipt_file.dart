import 'package:excel/excel.dart'
    show
        CellValue,
        Data,
        DoubleCellValue,
        Excel,
        FormulaCellValue,
        IntCellValue,
        TextCellValue;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un código de la entrada: cuántas unidades llegan en total y en qué filas
/// de Excel aparece (numeradas desde 1, como las ve la persona).
typedef ReceiptRow = ({String sku, int quantity, List<int> rows});

/// Una fila que no se puede cargar, y por qué.
typedef RowProblem = ({int row, String message});

typedef ReceiptParse = ({List<ReceiptRow> rows, List<RowProblem> problems});

/// Un archivo que no se puede leer como entrada; [message] le dice a la
/// persona qué hacer.
class ReceiptFileError implements Exception {
  const ReceiptFileError(this.message);

  final String message;

  @override
  String toString() => 'ReceiptFileError: $message';
}

/// Lee la entrada de mercadería de un archivo. Las pantallas lo usan por
/// [receiptFileReaderProvider]; los tests lo reemplazan.
abstract interface class ReceiptFileReader {
  /// Los códigos y cantidades del archivo, con los problemas de cada fila.
  /// Lanza [ReceiptFileError] si el archivo entero no sirve.
  ReceiptParse read(List<int> bytes, {required String fileName});
}

/// [ReceiptFileReader] de un `.xlsx` con el paquete `excel`: la primera hoja,
/// con las columnas Código y Cantidad buscadas por su título en las primeras
/// 10 filas. Las demás columnas se ignoran.
class ExcelReceiptFileReader implements ReceiptFileReader {
  const ExcelReceiptFileReader();

  static const maxBytes = 5 * 1024 * 1024;
  static const maxProducts = 500;

  /// El tope de una línea, el mismo que el de un movimiento suelto.
  static const maxQuantity = 1000000;

  /// Hasta qué fila se buscan los títulos (las guías traen un encabezado).
  static const _headerRows = 10;

  /// El SKU más largo del catálogo: un código más largo no puede existir.
  static const _maxSkuLength = 50;

  static const _codeTitles = {'codigo', 'cod', 'sku'};
  static const _quantityTitles = {'cantidad', 'cant', 'unidades'};

  static const _badQuantity =
      'La cantidad tiene que ser un número entero mayor que 0';
  static const _tooMany = 'La cantidad no puede pasar de $maxQuantity';

  @override
  ReceiptParse read(List<int> bytes, {required String fileName}) {
    if (!fileName.toLowerCase().endsWith('.xlsx')) {
      throw const ReceiptFileError(
        'Guarda el archivo como Excel (.xlsx) y vuelve a subirlo',
      );
    }
    if (bytes.length > maxBytes) {
      throw const ReceiptFileError('El archivo pasa de 5 MB');
    }
    final sheet = _firstSheet(bytes);
    final (:headerRow, :codeColumn, :quantityColumn) = _findHeader(sheet);

    final bySku = <String, ({int quantity, List<int> rows})>{};
    final problems = <RowProblem>[];
    for (var r = headerRow + 1; r < sheet.length; r++) {
      final row = sheet[r];
      final codeCell = _at(row, codeColumn);
      final quantityCell = _at(row, quantityColumn);
      if (_isBlank(codeCell) && _isBlank(quantityCell)) continue;
      final excelRow = r + 1;

      if (_problem(codeCell, quantityCell) case final message?) {
        problems.add((row: excelRow, message: message));
        continue;
      }
      final sku = _code(codeCell!);
      final quantity = _quantity(quantityCell)!;
      final previous = bySku[sku];
      bySku[sku] = (
        quantity: (previous?.quantity ?? 0) + quantity,
        rows: [...?previous?.rows, excelRow],
      );
    }

    // Un código repetido cuyas filas, sumadas, pasan del tope.
    for (final MapEntry(key: sku, value: line) in [...bySku.entries]) {
      if (line.quantity > maxQuantity) {
        bySku.remove(sku);
        problems.add((
          row: line.rows.last,
          message: 'Sumando sus filas, el código $sku pasa de $maxQuantity',
        ));
      }
    }

    if (bySku.length > maxProducts) {
      throw const ReceiptFileError(
        'El archivo trae más de 500 productos: divídelo en partes',
      );
    }
    if (bySku.isEmpty && problems.isEmpty) {
      throw const ReceiptFileError('El archivo no tiene filas con productos');
    }
    return (
      rows: [
        for (final MapEntry(key: sku, :value) in bySku.entries)
          (sku: sku, quantity: value.quantity, rows: value.rows),
      ],
      problems: problems,
    );
  }

  /// Las filas de la primera hoja del libro.
  static List<List<Data?>> _firstSheet(List<int> bytes) {
    try {
      final excel = Excel.decodeBytes(bytes);
      final first = excel.tables.values.firstOrNull;
      if (first == null) throw const FormatException('Sin hojas');
      return first.rows;
    } on Object {
      // Un archivo roto, vacío o protegido con contraseña (que no es un zip).
      throw const ReceiptFileError(
        'No pudimos leer el archivo: guárdalo como Excel (.xlsx) y vuelve a '
        'subirlo',
      );
    }
  }

  /// La fila de títulos: la primera de las 10 primeras que tiene un título
  /// de código y uno de cantidad.
  static ({int headerRow, int codeColumn, int quantityColumn}) _findHeader(
    List<List<Data?>> sheet,
  ) {
    for (var r = 0; r < sheet.length && r < _headerRows; r++) {
      int? code;
      int? quantity;
      for (final (c, data) in sheet[r].indexed) {
        if (data?.value case final TextCellValue title) {
          final key = _titleKey(title.toString());
          if (code == null && _codeTitles.contains(key)) code = c;
          if (quantity == null && _quantityTitles.contains(key)) quantity = c;
        }
      }
      if (code != null && quantity != null) {
        return (headerRow: r, codeColumn: code, quantityColumn: quantity);
      }
    }
    throw const ReceiptFileError(
      'No encontramos las columnas Código y Cantidad en la primera hoja',
    );
  }

  /// Un título en minúsculas, sin tildes, espacios ni puntos: "Cód." es
  /// "cod".
  static String _titleKey(String title) {
    const accents = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
    };
    final buffer = StringBuffer();
    for (final char in title.toLowerCase().split('')) {
      if (char == ' ' || char == '.' || char.trim().isEmpty) continue;
      buffer.write(accents[char] ?? char);
    }
    return buffer.toString();
  }

  /// Por qué no se puede cargar una fila con algo escrito, o null si se
  /// puede. Un problema por fila: el primero que se encuentra.
  static String? _problem(CellValue? code, CellValue? quantity) {
    // excel no guarda el resultado de una fórmula, solo la fórmula.
    if (code is FormulaCellValue) {
      return 'El código es una fórmula: en Excel, pégalo como valor';
    }
    if (code == null || _isBlank(code)) return 'Falta el código';
    if (quantity is FormulaCellValue) {
      return 'La cantidad es una fórmula: en Excel, pégala como valor';
    }
    final sku = _code(code);
    if (sku.length > _maxSkuLength) {
      return 'No hay un producto con el código $sku';
    }
    final count = _quantity(quantity);
    if (count == null) return _badQuantity;
    if (count > maxQuantity) return _tooMany;
    return null;
  }

  static CellValue? _at(List<Data?> row, int column) =>
      column < row.length ? row[column]?.value : null;

  static bool _isBlank(CellValue? value) =>
      value == null ||
      (value is TextCellValue && value.toString().trim().isEmpty);

  /// El código como texto: un número entero va sin `.0` y un texto conserva
  /// sus ceros de adelante.
  static String _code(CellValue value) => switch (value) {
    IntCellValue(:final value) => '$value',
    DoubleCellValue(:final value) when value.isFinite && value % 1 == 0 =>
      value.toInt().toString(),
    _ => value.toString().trim(),
  };

  /// La cantidad, si es un entero mayor que 0: un número sin decimales
  /// (Excel guarda 12 como 12.0) o un texto con solo dígitos.
  static int? _quantity(CellValue? value) {
    final quantity = switch (value) {
      IntCellValue(:final value) => value,
      DoubleCellValue(:final value) when value.isFinite && value % 1 == 0 =>
        value.toInt(),
      TextCellValue() => switch (value.toString().trim()) {
        final text when RegExp(r'^\d+$').hasMatch(text) => int.tryParse(text),
        _ => null,
      },
      _ => null,
    };
    return quantity != null && quantity > 0 ? quantity : null;
  }
}

final receiptFileReaderProvider = Provider<ReceiptFileReader>(
  (ref) => const ExcelReceiptFileReader(),
);
