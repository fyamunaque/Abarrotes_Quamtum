import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/inventory/inventory_routes.dart';
import 'package:abarrotes_server/src/inventory/inventory_service.dart';
import 'package:abarrotes_server/src/inventory/stock_alerts.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

/// POST /inventory/receipts: la entrada de mercadería de un Excel, con su
/// vista previa (dryRun) y la carga de todo o nada.
void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Entradas de mercadería', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late User staff;
    late Product arroz;
    late Product aceite;

    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        inventoryRoutes(
          const InventoryService(),
          StockAlerts(now: () => testNow),
          testGuards(google),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      staff = await insertStaff(session, 'uid-staff');
      final abarrotes = await Category.db.insertRow(
        session,
        Category(name: 'Abarrotes'),
      );
      Future<Product> insert(
        String sku,
        String name,
        int stock, {
        bool active = true,
      }) => Product.db.insertRow(
        session,
        Product(
          name: name,
          sku: sku,
          priceCents: 450,
          categoryId: abarrotes.id!,
          currentStock: stock,
          active: active,
        ),
      );
      arroz = await insert('1001', 'Arroz', 30);
      aceite = await insert('1002', 'Aceite', 5);
      await insert('1003', 'Sal', 12, active: false);
    });

    Future<ApiResult> receipt(
      List<(String, int)> items, {
      bool dryRun = false,
      String? reference,
    }) => client.post('/inventory/receipts', {
      'reference': ?reference,
      'items': [
        for (final (sku, quantity) in items) {'sku': sku, 'quantity': quantity},
      ],
      'dryRun': dryRun,
    }, as: 'uid-staff');

    Future<int> stockOf(Product product) async =>
        (await Product.db.findById(session, product.id!))!.currentStock;

    test(
      'la vista previa dice qué producto es cada código y no cambia nada',
      () async {
        final (status, body) = await receipt([
          ('1001', 12),
          ('1002', 3),
        ], dryRun: true);

        expect(status, 200);
        expect(body, {
          'items': [
            {
              'sku': '1001',
              'productId': arroz.id.toString(),
              'name': 'Arroz',
              'quantity': 12,
              'currentStock': 30,
              'newStock': 42,
            },
            {
              'sku': '1002',
              'productId': aceite.id.toString(),
              'name': 'Aceite',
              'quantity': 3,
              'currentStock': 5,
              'newStock': 8,
            },
          ],
          'problems': <Object>[],
        });
        expect(await stockOf(arroz), 30);
        expect(await stockOf(aceite), 5);
        expect(await InventoryMovement.db.count(session), 0);
      },
    );

    test('la vista previa lista los problemas', () async {
      final (status, body) = await receipt([
        ('1001', 12),
        ('9999', 2),
        ('1003', 1),
      ], dryRun: true);

      expect(status, 200);
      expect(body['problems'], [
        {'sku': '9999', 'message': 'No hay un producto con el código 9999'},
        {'sku': '1003', 'message': 'El producto 1003 está dado de baja'},
      ]);
      expect((body['items'] as List).map((item) => item['sku']), ['1001']);
      expect(await InventoryMovement.db.count(session), 0);
    });

    test('cargar suma el stock y deja un movimiento por producto', () async {
      final (status, body) = await receipt([
        ('1001', 12),
        ('1002', 3),
      ], reference: 'Guía 001-2345');

      expect(status, 201);
      expect(
        (body['items'] as List).map(
          (item) => (item['sku'], item['currentStock'], item['newStock']),
        ),
        [('1001', 30, 42), ('1002', 5, 8)],
      );
      expect(body['problems'], isEmpty);
      expect(await stockOf(arroz), 42);
      expect(await stockOf(aceite), 8);
      final movements = await InventoryMovement.db.find(
        session,
        orderBy: (movement) => movement.quantity,
      );
      expect(
        movements.map(
          (m) => (m.productId, m.type, m.quantity, m.reason, m.userId),
        ),
        [
          (
            aceite.id,
            MovementType.incoming,
            3,
            'Entrada de mercadería · Guía 001-2345',
            staff.id,
          ),
          (
            arroz.id,
            MovementType.incoming,
            12,
            'Entrada de mercadería · Guía 001-2345',
            staff.id,
          ),
        ],
      );

      // Sin referencia, el motivo es solo "Entrada de mercadería".
      await receipt([('1001', 1)]);
      final last = await InventoryMovement.db.findFirstRow(
        session,
        where: (movement) => movement.quantity.equals(1),
      );
      expect(last!.reason, 'Entrada de mercadería');
      expect(await stockOf(arroz), 43);
    });

    test('con un problema no carga nada', () async {
      final (status, body) = await receipt([('1001', 12), ('9999', 2)]);

      expect(status, 400);
      expect(
        body['message'],
        'La entrada tiene problemas: corrige el archivo y vuelve a cargarla',
      );
      expect(body['problems'], [
        {'sku': '9999', 'message': 'No hay un producto con el código 9999'},
      ]);
      expect(await stockOf(arroz), 30);
      expect(await InventoryMovement.db.count(session), 0);
    });

    test(
      'un producto dado de baja después de la vista previa no se carga',
      () async {
        final preview = await receipt([('1002', 3)], dryRun: true);
        expect(preview.$2['problems'], isEmpty);

        await Product.db.updateRow(
          session,
          aceite.copyWith(active: false),
          columns: (product) => [product.active],
        );
        final (status, body) = await receipt([('1002', 3)]);

        expect(status, 400);
        expect(body['problems'], [
          {'sku': '1002', 'message': 'El producto 1002 está dado de baja'},
        ]);
        expect(await stockOf(aceite), 5);
        expect(await InventoryMovement.db.count(session), 0);
      },
    );

    test('los datos inválidos son 400', () async {
      Future<Object?> messageOf(Map<String, Object?> body) async {
        final (status, json) = await client.post(
          '/inventory/receipts',
          body,
          as: 'uid-staff',
        );
        expect(status, 400);
        return json['message'];
      }

      expect(await messageOf({'items': <Object>[], 'dryRun': true}), [
        'items debe tener entre 1 y 500 elementos',
      ]);
      expect(
        await messageOf({
          'items': [
            for (var i = 0; i < 501; i++) {'sku': '$i', 'quantity': 1},
          ],
          'dryRun': true,
        }),
        ['items debe tener entre 1 y 500 elementos'],
      );
      expect(
        await messageOf({
          'items': [
            {'sku': '1001', 'quantity': 0},
          ],
          'dryRun': true,
        }),
        ['items[0].quantity debe estar entre 1 y 1000000'],
      );
      // El mismo tope que un movimiento suelto: un cero de más en el Excel
      // no carga millones de unidades.
      expect(
        await messageOf({
          'items': [
            {'sku': '1001', 'quantity': 1000001},
          ],
          'dryRun': true,
        }),
        ['items[0].quantity debe estar entre 1 y 1000000'],
      );
      expect(
        await messageOf({
          'items': [
            {'sku': '1001', 'quantity': 2},
            {'sku': ' 1001 ', 'quantity': 3},
          ],
          'dryRun': true,
        }),
        ['items repite el código 1001'],
      );
      expect(
        await messageOf({
          'reference': 'x' * 81,
          'items': [
            {'sku': '1001', 'quantity': 2},
          ],
          'dryRun': true,
        }),
        ['reference admite como máximo 80 caracteres'],
      );
      expect(await InventoryMovement.db.count(session), 0);
    });
  });
}
