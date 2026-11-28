import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/inventory/receipt_file.dart';

/// Leer la entrada de mercadería de un Excel: los títulos de las columnas,
/// los códigos, las cantidades y los archivos que no sirven.
void main() {
  const reader = ExcelReceiptFileReader();

  /// Un libro con [rows] en su primera hoja (la fila 0 de la lista es la
  /// fila 1 de Excel). Un String es texto, un int o double es número.
  List<int> book(List<List<Object?>> rows) {
    final excel = Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet()!];
    for (final (r, row) in rows.indexed) {
      for (final (c, value) in row.indexed) {
        final cell = switch (value) {
          null => null,
          final String text => TextCellValue(text),
          final int number => IntCellValue(number),
          final double number => DoubleCellValue(number),
          final CellValue value => value,
          _ => throw ArgumentError(value),
        };
        if (cell == null) continue;
        sheet.updateCell(
          CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
          cell,
        );
      }
    }
    return excel.encode()!;
  }

  ReceiptParse read(List<List<Object?>> rows, {String name = 'guia.xlsx'}) =>
      reader.read(book(rows), fileName: name);

  /// Las filas leídas como listas `[sku, quantity, rows]`, para compararlas
  /// por su contenido (un record con una lista adentro no se compara así).
  List<List<Object>> lines(ReceiptParse parse) => [
    for (final row in parse.rows) [row.sku, row.quantity, row.rows],
  ];

  Matcher fails(String message) => throwsA(
    isA<ReceiptFileError>().having((e) => e.message, 'message', message),
  );

  test('lee código y cantidad por sus títulos', () {
    final parse = read([
      ['Código', 'Descripción', 'Cantidad'],
      [1001, 'Arroz extra 5 kg', 12],
      ['1002', 'Aceite 1 L', 3],
    ]);

    expect(lines(parse), [
      [
        '1001',
        12,
        [2],
      ],
      [
        '1002',
        3,
        [3],
      ],
    ]);
    expect(parse.problems, isEmpty);
  });

  test('encuentra los títulos debajo de un encabezado', () {
    final parse = read([
      ['Guía de remisión N.º 001-2345'],
      ['Proveedor: Distribuidora Andina'],
      [],
      ['SKU', 'Producto', 'Cant.'],
      [1001, 'Arroz extra 5 kg', 12],
    ]);

    expect(lines(parse), [
      [
        '1001',
        12,
        [5],
      ],
    ]);
  });

  test('títulos con tildes, mayúsculas y puntos', () {
    expect(
      lines(
        read([
          ['CÓDIGO', 'Unidades'],
          ['1001', 4],
        ]),
      ),
      [
        [
          '1001',
          4,
          [2],
        ],
      ],
    );
    expect(
      lines(
        read([
          [' Cód. ', 'Cant'],
          ['1001', 4],
        ]),
      ),
      [
        [
          '1001',
          4,
          [2],
        ],
      ],
    );
  });

  test('el código numérico va sin .0 y el de texto conserva sus ceros', () {
    final parse = read([
      ['Código', 'Cantidad'],
      [1001, 1],
      ['0012', 2],
      [' 1003 ', 3],
      [7751234567890.0, 4],
    ]);

    expect(parse.rows.map((row) => row.sku), [
      '1001',
      '0012',
      '1003',
      '7751234567890',
    ]);
  });

  test('las cantidades de Excel', () {
    final parse = read([
      ['Código', 'Cantidad'],
      ['1001', 12.0],
      ['1002', 12.5],
      ['1003', 0],
      ['1004', -3],
      ['1005', 'doce'],
      ['1006', ' 7 '],
      ['1007', null],
      ['1008', 1000000],
      // Un cero de más: el mismo tope que un movimiento suelto.
      ['1009', 10000000],
    ]);

    expect(lines(parse), [
      [
        '1001',
        12,
        [2],
      ],
      // Un número guardado como texto (lo que exportan algunos sistemas).
      [
        '1006',
        7,
        [7],
      ],
      [
        '1008',
        1000000,
        [9],
      ],
    ]);
    const message = 'La cantidad tiene que ser un número entero mayor que 0';
    expect(parse.problems, [
      (row: 3, message: message),
      (row: 4, message: message),
      (row: 5, message: message),
      (row: 6, message: message),
      (row: 8, message: message),
      (row: 10, message: 'La cantidad no puede pasar de 1000000'),
    ]);
  });

  test('un código repetido que suma más de 1000000', () {
    final parse = read([
      ['Código', 'Cantidad'],
      ['1001', 600000],
      ['1002', 5],
      ['1001', 500000],
    ]);

    expect(lines(parse), [
      [
        '1002',
        5,
        [3],
      ],
    ]);
    expect(parse.problems, [
      (row: 4, message: 'Sumando sus filas, el código 1001 pasa de 1000000'),
    ]);
  });

  test('una fórmula pide pegar el valor', () {
    final parse = read([
      ['Código', 'Cantidad'],
      ['1001', const FormulaCellValue('6*2')],
      [const FormulaCellValue('A2'), 3],
    ]);

    expect(parse.rows, isEmpty);
    expect(parse.problems, [
      (
        row: 2,
        message: 'La cantidad es una fórmula: en Excel, pégala como valor',
      ),
      (
        row: 3,
        message: 'El código es una fórmula: en Excel, pégalo como valor',
      ),
    ]);
  });

  test('salta las filas vacías y suma los códigos repetidos', () {
    final parse = read([
      ['Código', 'Descripción', 'Cantidad'],
      ['1001', 'Arroz', 12],
      [],
      [null, 'Una nota sin código ni cantidad', null],
      ['1001', 'Arroz (segunda línea)', 3],
      ['1002', 'Aceite', 1],
    ]);

    expect(lines(parse), [
      [
        '1001',
        15,
        [2, 5],
      ],
      [
        '1002',
        1,
        [6],
      ],
    ]);
    expect(parse.problems, isEmpty);
  });

  test('falta el código', () {
    final parse = read([
      ['Código', 'Cantidad'],
      ['1001', 2],
      [null, 5],
      ['  ', 1],
    ]);

    expect(lines(parse), [
      [
        '1001',
        2,
        [2],
      ],
    ]);
    expect(parse.problems, [
      (row: 3, message: 'Falta el código'),
      (row: 4, message: 'Falta el código'),
    ]);
  });

  test('un código de más de 50 caracteres no existe', () {
    final long = '9' * 51;
    final parse = read([
      ['Código', 'Cantidad'],
      [long, 2],
    ]);

    expect(parse.rows, isEmpty);
    expect(parse.problems, [
      (row: 2, message: 'No hay un producto con el código $long'),
    ]);
  });

  test('sin las columnas, un .xls, un archivo roto, vacío, más de 5 MB o de 500 productos', () {
    expect(
      () => read([
        ['Producto', 'Cantidad'],
        ['Arroz', 2],
      ]),
      fails('No encontramos las columnas Código y Cantidad en la primera hoja'),
    );
    // Los títulos después de la fila 10 no cuentan.
    expect(
      () => read([
        for (var i = 0; i < 10; i++) ['Encabezado $i'],
        ['Código', 'Cantidad'],
        ['1001', 2],
      ]),
      fails('No encontramos las columnas Código y Cantidad en la primera hoja'),
    );
    final xlsx = book([
      ['Código', 'Cantidad'],
      ['1001', 2],
    ]);
    for (final name in ['guia.xls', 'guia.csv', 'guia']) {
      expect(
        () => reader.read(xlsx, fileName: name),
        fails('Guarda el archivo como Excel (.xlsx) y vuelve a subirlo'),
      );
    }
    // La extensión en mayúsculas sirve.
    expect(reader.read(xlsx, fileName: 'GUIA.XLSX').rows, hasLength(1));
    const unreadable =
        'No pudimos leer el archivo: guárdalo como Excel (.xlsx) y vuelve a '
        'subirlo';
    expect(
      () => reader.read([1, 2, 3, 4, 5], fileName: 'guia.xlsx'),
      fails(unreadable),
    );
    expect(
      () => reader.read(const [], fileName: 'guia.xlsx'),
      fails(unreadable),
    );
    expect(
      () => read([
        ['Código', 'Cantidad'],
        [],
      ]),
      fails('El archivo no tiene filas con productos'),
    );
    expect(
      () => reader.read(
        List.filled(5 * 1024 * 1024 + 1, 0),
        fileName: 'guia.xlsx',
      ),
      fails('El archivo pasa de 5 MB'),
    );
    expect(
      () => read([
        ['Código', 'Cantidad'],
        for (var i = 0; i < 501; i++) ['${2000 + i}', 1],
      ]),
      fails('El archivo trae más de 500 productos: divídelo en partes'),
    );
    // 500 productos distintos (y uno repetido) sí se leen.
    expect(
      read([
        ['Código', 'Cantidad'],
        for (var i = 0; i < 500; i++) ['${2000 + i}', 1],
        ['2000', 1],
      ]).rows,
      hasLength(500),
    );
  });
}
