import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/store/store_routes.dart';
import 'package:abarrotes_server/src/store/store_settings_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Datos de la tienda', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late User admin;

    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        storeRoutes(const StoreSettingsService(), testGuards(google)),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      admin = await insertStaff(session, 'uid-admin');
      await insertStaff(
        session,
        'uid-encargada',
        permissions: {Permission.storeManage},
      );
      await insertStaff(session, 'uid-cajera', roleName: 'Cajera');
      await insertUser(session, 'uid-cliente');
    });

    const store = {
      'name': "Neil's Food Services",
      'address': 'Av. Arequipa 1234, Lince',
      'reference': 'Frente al parque',
      'phone': '987654321',
      'openingHours': 'Lun a sáb de 8 a 20 h',
      'pickupInstructions': 'Muestra tu código en caja.',
    };

    /// Sin tarifa: base y por km en 0, el ajuste por calles en 130, sin
    /// zona y sin envío gratis.
    const noRates = {
      'deliveryBase': '0',
      'deliveryPerKm': '0',
      'deliveryRoadFactorPercent': 130,
      'deliveryZoneKm': null,
      'freeDeliveryFrom': null,
    };

    test('sin cargar todavía, el GET público da los de por defecto', () async {
      final (status, body) = await client.get('/store');

      expect(status, 200);
      expect(body, {
        'name': "Neil's Food Services",
        'address': '',
        'reference': null,
        'phone': null,
        'openingHours': null,
        'pickupInstructions': null,
        'latitude': null,
        'longitude': null,
        ...noRates,
        'notice': null,
        'updatedAt': null,
      });
      expect(await StoreSettings.db.count(session), 0);
    });

    test(
      'con store.manage se cargan y después se editan: una sola fila',
      () async {
        final (created, first) = await client.patch(
          '/store',
          store,
          as: 'uid-encargada',
        );
        expect(created, 200);
        expect(first, {
          ...store,
          'latitude': null,
          'longitude': null,
          ...noRates,
          'notice': null,
          'updatedAt': isA<String>(),
        });

        final (edited, second) = await client.patch('/store', {
          'openingHours': 'Todos los días de 7 a 22 h',
          'reference': null,
        }, as: 'uid-admin');
        expect(edited, 200);
        expect(second['openingHours'], 'Todos los días de 7 a 22 h');
        expect(second['reference'], isNull);
        expect(second['address'], store['address']);

        final rows = await StoreSettings.db.find(session);
        expect(rows, hasLength(1));
        expect(rows.single.updatedByUserId, admin.id);
        final (_, public) = await client.get('/store');
        expect(public['openingHours'], 'Todos los días de 7 a 22 h');
      },
    );

    test('la ubicación de la tienda va completa y en rango', () async {
      final (status, body) = await client.patch('/store', {
        ...store,
        'latitude': -12.087,
        'longitude': -77.039,
      }, as: 'uid-admin');
      expect(status, 200);
      expect((body['latitude'], body['longitude']), (-12.087, -77.039));

      final (half, halfError) = await client.patch('/store', {
        'latitude': -12.0,
      }, as: 'uid-admin');
      expect(half, 400);
      expect(halfError['message'], ['latitude y longitude van juntas']);
      final (far, _) = await client.patch('/store', {
        'latitude': 95.0,
        'longitude': -77.0,
      }, as: 'uid-admin');
      expect(far, 400);

      final (_, cleared) = await client.patch('/store', {
        'latitude': null,
        'longitude': null,
      }, as: 'uid-admin');
      expect((cleared['latitude'], cleared['longitude']), (null, null));
    });

    test('las tarifas del delivery se guardan y se leen', () async {
      final (status, body) = await client.patch('/store', {
        ...store,
        'deliveryBase': 3.5,
        'deliveryPerKm': 1.2,
        'deliveryRoadFactorPercent': 140,
        'deliveryZoneKm': 6.5,
        'freeDeliveryFrom': 150,
      }, as: 'uid-encargada');
      expect(status, 200);
      expect(body, {
        ...store,
        'latitude': null,
        'longitude': null,
        'deliveryBase': '3.5',
        'deliveryPerKm': '1.2',
        'deliveryRoadFactorPercent': 140,
        'deliveryZoneKm': 6.5,
        'freeDeliveryFrom': '150',
        'notice': null,
        'updatedAt': isA<String>(),
      });
      final row = (await StoreSettings.db.find(session)).single;
      expect(
        (
          row.deliveryBaseCents,
          row.deliveryPerKmCents,
          row.deliveryZoneMeters,
          row.freeDeliveryFromCents,
        ),
        (350, 120, 6500, 15000),
      );

      // Editar otra cosa no las toca; null quita la zona y el envío gratis.
      final (_, other) = await client.patch('/store', {
        'phone': '912345678',
      }, as: 'uid-admin');
      expect(other['deliveryPerKm'], '1.2');
      final (_, cleared) = await client.patch('/store', {
        'deliveryZoneKm': null,
        'freeDeliveryFrom': null,
      }, as: 'uid-admin');
      expect(
        (cleared['deliveryZoneKm'], cleared['freeDeliveryFrom']),
        (
          null,
          null,
        ),
      );
      expect(cleared['deliveryBase'], '3.5');
      final (_, public) = await client.get('/store');
      expect(public['deliveryRoadFactorPercent'], 140);
    });

    test('las tarifas van en su rango', () async {
      await client.patch('/store', store, as: 'uid-admin');

      final (status, error) = await client.patch('/store', {
        'deliveryBase': 100.5,
        'deliveryPerKm': 51,
        'deliveryRoadFactorPercent': 99,
        'deliveryZoneKm': 0.4,
        'freeDeliveryFrom': -1,
      }, as: 'uid-admin');
      expect(status, 400);
      expect(error['message'], [
        'deliveryBase debe estar entre 0 y 100',
        'deliveryPerKm debe estar entre 0 y 50',
        'deliveryRoadFactorPercent debe estar entre 100 y 300',
        'deliveryZoneKm debe estar entre 0.5 y 50',
        'freeDeliveryFrom debe estar entre 0 y 99999999.99',
      ]);

      final (tooFar, farError) = await client.patch('/store', {
        'deliveryRoadFactorPercent': 301,
        'deliveryZoneKm': 50.5,
        'deliveryBase': null,
      }, as: 'uid-admin');
      expect(tooFar, 400);
      expect(farError['message'], [
        'deliveryBase no puede ser null',
        'deliveryRoadFactorPercent debe estar entre 100 y 300',
        'deliveryZoneKm debe estar entre 0.5 y 50',
      ]);
      final row = (await StoreSettings.db.find(session)).single;
      expect(row.deliveryRoadFactorPercent, 130);
    });

    test('el aviso se guarda y se lee', () async {
      final (status, body) = await client.patch('/store', {
        ...store,
        'notice': {
          'text': '  Usa el código VERANO-10 y ahorra 10% en tu primer pedido ',
          'target': {'type': 'promotions'},
        },
      }, as: 'uid-encargada');

      expect(status, 200, reason: '$body');
      expect(body['notice'], {
        'text': 'Usa el código VERANO-10 y ahorra 10% en tu primer pedido',
        'target': {'type': 'promotions', 'id': null, 'search': null},
      });
      final (_, public) = await client.get('/store');
      expect(public['notice'], body['notice']);
      // Editar otra cosa no lo toca.
      final (_, other) = await client.patch('/store', {
        'phone': '912345678',
      }, as: 'uid-admin');
      expect(other['notice'], body['notice']);
    });

    test('el aviso sin destino', () async {
      final (_, body) = await client.patch('/store', {
        ...store,
        'notice': {'text': 'Atendemos hasta las 8 pm'},
      }, as: 'uid-admin');

      expect(body['notice'], {
        'text': 'Atendemos hasta las 8 pm',
        'target': null,
      });
      final (_, search) = await client.patch('/store', {
        'notice': {
          'text': 'Quesos frescos',
          'target': {'type': 'search', 'search': 'queso'},
        },
      }, as: 'uid-admin');
      expect(search['notice']['target'], {
        'type': 'search',
        'id': null,
        'search': 'queso',
      });
    });

    test('null quita el aviso', () async {
      await client.patch('/store', {
        ...store,
        'notice': {
          'text': 'Usa el código VERANO-10',
          'target': {'type': 'catalog'},
        },
      }, as: 'uid-admin');

      final (_, body) = await client.patch('/store', {
        'notice': null,
      }, as: 'uid-admin');

      expect(body['notice'], isNull);
      final row = (await StoreSettings.db.find(session)).single;
      expect(
        (row.noticeText, row.noticeTargetType, row.noticeTargetSearch),
        (null, null, null),
      );
    });

    test('el texto del aviso va de 1 a 120 y su destino se valida', () async {
      await client.patch('/store', store, as: 'uid-admin');

      final (status, error) = await client.patch('/store', {
        'notice': {'text': 'x' * 121},
      }, as: 'uid-admin');
      expect(status, 400);
      expect(error['message'], [
        'notice.text admite como máximo 120 caracteres',
      ]);
      final (empty, _) = await client.patch('/store', {
        'notice': {'text': '   '},
      }, as: 'uid-admin');
      expect(empty, 400);
      final (_, noId) = await client.patch('/store', {
        'notice': {
          'text': 'Embutidos',
          'target': {'type': 'category'},
        },
      }, as: 'uid-admin');
      expect(noId['message'], [
        'notice.target.id es obligatorio para category',
      ]);
    });

    test('nombre y dirección no quedan vacíos; el resto se valida', () async {
      // La primera vez falta la dirección.
      final (status, error) = await client.patch('/store', {
        'phone': '987654321',
      }, as: 'uid-admin');
      expect(
        (status, error['message']),
        (
          400,
          'Falta la dirección de la tienda',
        ),
      );

      final (_, invalid) = await client.patch('/store', {
        'name': '',
        'address': null,
        'phone': '9' * 31,
        'color': 'rojo',
      }, as: 'uid-admin');
      expect(invalid['message'], [
        'La propiedad color no está permitida',
        'name debe ser un texto no vacío',
        'address no puede ser null',
        'phone admite como máximo 30 caracteres',
      ]);
      expect(await StoreSettings.db.count(session), 0);
    });

    test('editar pide store.manage; ver no pide nada', () async {
      expect((await client.patch('/store', store)).$1, 401);
      expect(
        (await client.patch('/store', store, as: 'uid-cliente')).$1,
        403,
      );
      expect((await client.patch('/store', store, as: 'uid-cajera')).$1, 403);
      expect((await client.get('/store', as: 'uid-cliente')).$1, 200);
    });
  });
}
