import 'package:abarrotes_server/src/banners/banners_routes.dart';
import 'package:abarrotes_server/src/banners/banners_service.dart';
import 'package:abarrotes_server/src/banners/store_link_targets.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Los destinos que existen en la prueba: solo los de [known].
class _KnownTargets implements StoreLinkTargets {
  final known = <UuidValue>{};

  @override
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  ) async => ids.intersection(known);
}

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Los banners en el panel', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late _KnownTargets targets;

    // testNow cae el 1 de octubre de 2026 en Lima.
    const embutidos = '01890a5d-ac96-774b-bcce-b302099a8057';

    setUp(() async {
      session = sessionBuilder.build();
      targets = _KnownTargets()..known.add(UuidValue.withValidation(embutidos));
      final server = await serveRoutes(
        () => session,
        bannersRoutes(
          BannersService(targets: targets, now: () => testNow),
          testGuards(google),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-admin');
      await insertStaff(session, 'uid-cajera', roleName: 'Cajera');
    });

    Future<Map<String, dynamic>> create(
      String name, {
      String placement = 'carousel',
      Map<String, Object?> target = const {'type': 'promotions'},
      Map<String, Object?> extra = const {},
    }) async {
      final (status, body) = await client.post('/banners', {
        'name': name,
        'placement': placement,
        'target': target,
        ...extra,
      }, as: 'uid-admin');
      expect(status, 201, reason: '$body');
      return body;
    }

    /// Le pone una imagen de escritorio directo en la base (las subidas van
    /// en la Tarea 3).
    Future<void> giveImage(Object? id) async {
      final banner = (await StoreBanner.db.findById(
        session,
        UuidValue.withValidation(id! as String),
      ))!;
      await StoreBanner.db.updateRow(
        session,
        banner.copyWith(desktopImageUrl: '/images/banners/$id/a.jpg'),
      );
    }

    Future<List<String>> namesIn(String placement) async {
      final (_, body) = await client.get('/banners', as: 'uid-admin');
      return [
        for (final banner in (body['data'] as List).cast<Map>())
          if (banner['placement'] == placement) banner['name'] as String,
      ];
    }

    test('crear un banner: apagado y al final de su lugar', () async {
      final first = await create('Semana del embutido');
      final second = await create('Delivery a tu negocio');

      expect(first, {
        'id': isA<String>(),
        'name': 'Semana del embutido',
        'placement': 'carousel',
        'desktopImage': null,
        'phoneImage': null,
        'target': {'type': 'promotions', 'id': null, 'search': null},
        'startDate': null,
        'endDate': null,
        'active': false,
        'position': 0,
        'status': 'disabled',
        'targetMissing': false,
      });
      expect(second['position'], 1);
      expect(await namesIn('carousel'), [
        'Semana del embutido',
        'Delivery a tu negocio',
      ]);
    });

    test('el destino se valida', () async {
      final (status, body) = await client.post('/banners', {
        'name': 'Sin id',
        'placement': 'carousel',
        'target': {'type': 'category'},
      }, as: 'uid-admin');
      expect(status, 400);
      expect(body['message'], ['target.id es obligatorio para category']);

      final (_, search) = await client.post('/banners', {
        'name': 'Sin texto',
        'placement': 'carousel',
        'target': {'type': 'search'},
      }, as: 'uid-admin');
      expect(search['message'], ['target.search es obligatorio para search']);

      final (_, extra) = await client.post('/banners', {
        'name': 'Con id de más',
        'placement': 'carousel',
        'target': {'type': 'promotions', 'id': embutidos},
      }, as: 'uid-admin');
      expect(extra['message'], ['target.id no va con promotions']);

      final (missing, missingBody) = await client.post('/banners', {
        'name': 'Categoría borrada',
        'placement': 'carousel',
        'target': {
          'type': 'category',
          'id': '01890a5d-ac96-774b-bcce-b302099a8058',
        },
      }, as: 'uid-admin');
      expect(
        (missing, missingBody['message']),
        (
          400,
          'Ese destino ya no existe',
        ),
      );

      final ok = await create(
        'Embutidos',
        target: {'type': 'category', 'id': embutidos},
      );
      expect(ok['target'], {
        'type': 'category',
        'id': embutidos,
        'search': null,
      });
      final query = await create(
        'Queso',
        target: {'type': 'search', 'search': '  queso fresco '},
      );
      expect(query['target'], {
        'type': 'search',
        'id': null,
        'search': 'queso fresco',
      });
    });

    test('editar: nombre, lugar, destino y fechas', () async {
      final a = await create('A');
      await create('M', placement: 'middle');

      final (status, body) = await client.patch('/banners/${a['id']}', {
        'name': 'Semana del embutido',
        'placement': 'middle',
        'target': {'type': 'catalog'},
        'startDate': '2026-10-05',
        'endDate': '2026-10-12',
      }, as: 'uid-admin');

      expect(status, 200);
      expect(body['name'], 'Semana del embutido');
      expect(body['target'], {'type': 'catalog', 'id': null, 'search': null});
      expect(
        (body['startDate'], body['endDate']),
        ('2026-10-05', '2026-10-12'),
      );
      // Al cambiar de lugar, queda último en el nuevo.
      expect(body['position'], 1);
      expect(await namesIn('middle'), ['M', 'Semana del embutido']);

      // null borra una fecha.
      final (clearedStatus, cleared) = await client.patch(
        '/banners/${a['id']}',
        {'endDate': null},
        as: 'uid-admin',
      );
      expect(clearedStatus, 200, reason: '$cleared');
      expect((cleared['startDate'], cleared['endDate']), ('2026-10-05', null));
    });

    test('no se prende sin imagen de escritorio', () async {
      final a = await create('A');

      final (status, body) = await client.patch('/banners/${a['id']}', {
        'active': true,
      }, as: 'uid-admin');
      expect((status, body['message']), (400, 'Sube la imagen de escritorio'));

      await giveImage(a['id']);
      final (on, onBody) = await client.patch('/banners/${a['id']}', {
        'active': true,
      }, as: 'uid-admin');
      expect((on, onBody['active'], onBody['status']), (200, true, 'active'));
    });

    test('las fechas al revés son 400', () async {
      final (status, body) = await client.post('/banners', {
        'name': 'Al revés',
        'placement': 'carousel',
        'target': {'type': 'promotions'},
        'startDate': '2026-10-10',
        'endDate': '2026-10-09',
      }, as: 'uid-admin');
      expect(
        (status, body['message']),
        (
          400,
          'endDate no puede ser antes de startDate',
        ),
      );

      // También combinando con la que ya tenía.
      final a = await create('A', extra: {'startDate': '2026-10-10'});
      final (edited, _) = await client.patch('/banners/${a['id']}', {
        'endDate': '2026-10-01',
      }, as: 'uid-admin');
      expect(edited, 400);
    });

    test('ordenar', () async {
      final a = await create('A');
      final b = await create('B');
      final c = await create('C');

      final (status, body) = await client.post('/banners/reorder', {
        'placement': 'carousel',
        'ids': [c['id'], a['id'], b['id']],
      }, as: 'uid-admin');

      expect(status, 200);
      expect(
        [
          for (final banner in (body['data'] as List).cast<Map>())
            (banner['name'], banner['position']),
        ],
        [('C', 0), ('A', 1), ('B', 2)],
      );
    });

    test('ordenar con ids de otro lugar, repetidos o incompletos es 400 y no '
        'cambia nada', () async {
      final a = await create('A');
      final b = await create('B');
      final m = await create('M', placement: 'middle');

      for (final ids in [
        [b['id'], m['id']],
        [b['id'], b['id']],
        [b['id']],
        [b['id'], a['id'], m['id']],
      ]) {
        final (status, body) = await client.post('/banners/reorder', {
          'placement': 'carousel',
          'ids': ids,
        }, as: 'uid-admin');
        expect(
          (status, body['message']),
          (
            400,
            'ids tiene que traer cada banner de ese lugar una vez',
          ),
          reason: '$ids',
        );
      }
      expect(await namesIn('carousel'), ['A', 'B']);
    });

    test('borrar', () async {
      final a = await create('A');

      final (status, _) = await client.delete(
        '/banners/${a['id']}',
        as: 'uid-admin',
      );
      expect(status, 204);
      expect(await namesIn('carousel'), isEmpty);
      final (again, body) = await client.delete(
        '/banners/${a['id']}',
        as: 'uid-admin',
      );
      expect((again, body['message']), (404, 'Banner no encontrado'));
    });

    test('el estado de cada uno', () async {
      final scheduled = await create(
        'Programado',
        extra: {'startDate': '2026-10-05'},
      );
      final expired = await create(
        'Terminado',
        extra: {'endDate': '2026-09-30'},
      );
      final current = await create(
        'Vigente',
        extra: {'startDate': '2026-10-01', 'endDate': '2026-10-01'},
      );
      await create('Apagado');
      for (final banner in [scheduled, expired, current]) {
        await giveImage(banner['id']);
        await client.patch('/banners/${banner['id']}', {
          'active': true,
        }, as: 'uid-admin');
      }

      final (_, body) = await client.get('/banners', as: 'uid-admin');
      expect(
        {
          for (final banner in (body['data'] as List).cast<Map>())
            banner['name']: banner['status'],
        },
        {
          'Programado': 'scheduled',
          'Terminado': 'expired',
          'Vigente': 'active',
          'Apagado': 'disabled',
        },
      );
    });

    test('solo con promotions.manage', () async {
      expect((await client.get('/banners')).$1, 401);
      expect((await client.get('/banners', as: 'uid-cajera')).$1, 403);
      expect(
        (await client.post('/banners', {
          'name': 'A',
          'placement': 'carousel',
          'target': {'type': 'promotions'},
        }, as: 'uid-cajera')).$1,
        403,
      );
    });
  });
}
