import 'package:abarrotes_server/src/common/http_json.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/users/address_book_service.dart';
import 'package:abarrotes_server/src/users/addresses_routes.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('La libreta de direcciones', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late User ana;

    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        addressesRoutes(const AddressBookService(), testGuards(google)),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      ana = await insertUser(session, 'uid-ana');
      await insertUser(session, 'uid-beto');
    });

    Future<ApiResult> add(Map<String, Object?> body, {String as = 'uid-ana'}) =>
        client.post('/users/me/addresses', body, as: as);

    Map<String, Object?> home([String line = 'Av. Arequipa 1234, Lince']) => {
      'kind': 'home',
      'line': line,
    };

    Future<List<Object?>> list({String as = 'uid-ana'}) async =>
        (await client.get('/users/me/addresses', as: as)).$2 as List<Object?>;

    test('la primera es la principal y la lista la pone primero', () async {
      final (status, first) = await add({
        ...home(),
        'details': 'Dpto 402',
        'reference': 'Frente al parque',
        'latitude': -12.0853,
        'longitude': -77.0346,
      });
      expect(status, 201);
      expect(first, {
        'id': isA<String>(),
        'kind': 'home',
        'name': null,
        'line': 'Av. Arequipa 1234, Lince',
        'details': 'Dpto 402',
        'reference': 'Frente al parque',
        'latitude': -12.0853,
        'longitude': -77.0346,
        'isDefault': true,
      });
      final (_, second) = await add({
        'kind': 'work',
        'line': 'Av. Javier Prado Este 2465',
      });
      expect(second['isDefault'], isFalse);

      final addresses = await list();
      expect([for (final a in addresses) (a as Map)['kind']], ['home', 'work']);
    });

    test('marcar otra como principal desmarca la anterior', () async {
      await add(home());
      final (_, work) = await add({'kind': 'work', 'line': 'Av. Javier Prado'});

      final (status, body) = await client.patch(
        '/users/me/addresses/${work['id']}',
        {'isDefault': true},
        as: 'uid-ana',
      );

      expect(status, 200);
      expect(body['isDefault'], isTrue);
      final addresses = await list();
      expect(
        [for (final a in addresses) ((a as Map)['kind'], a['isDefault'])],
        [('work', true), ('home', false)],
      );
      final (unset, _) = await client.patch(
        '/users/me/addresses/${work['id']}',
        {'isDefault': false},
        as: 'uid-ana',
      );
      expect(unset, 400);
    });

    test('borrar la principal pasa la marca a la más nueva', () async {
      final (_, first) = await add(home());
      await add({'kind': 'work', 'line': 'Av. Javier Prado'});
      await add({
        'kind': 'other',
        'name': 'Casa de mamá',
        'line': 'Jr. Lima 5',
      });

      final (status, _) = await client.delete(
        '/users/me/addresses/${first['id']}',
        as: 'uid-ana',
      );

      expect(status, 204);
      final addresses = await list();
      expect(
        [for (final a in addresses) ((a as Map)['name'], a['isDefault'])],
        [('Casa de mamá', true), (null, false)],
      );
    });

    test('la 11.ª es 409', () async {
      for (var i = 0; i < AddressBookService.maxAddresses; i++) {
        expect((await add(home('Calle $i'))).$1, 201);
      }

      final (status, body) = await add(home('Una más'));

      expect(status, 409);
      expect(
        body['message'],
        'Ya tienes 10 direcciones: borra una para agregar otra',
      );
    });

    test('Otra pide nombre; Casa no lo acepta', () async {
      expect((await add({'kind': 'other', 'line': 'Jr. Lima 5'})).$1, 400);
      expect((await add({...home(), 'name': 'Mi casa'})).$1, 400);
      expect(
        (await add({
          'kind': 'other',
          'name': 'Casa de mamá',
          'line': 'Jr. 5',
        })).$1,
        201,
      );
    });

    test('la ubicación va completa y en rango', () async {
      expect((await add({...home(), 'latitude': -12.0})).$1, 400);
      expect(
        (await add({...home(), 'latitude': -95.0, 'longitude': -77.0})).$1,
        400,
      );
      expect(
        (await add({...home(), 'latitude': -12.0, 'longitude': 181.0})).$1,
        400,
      );
      expect((await add({...home(), 'line': ''})).$1, 400);
    });

    test('la de otro cliente es 404', () async {
      final (_, mine) = await add(home());

      final (patch, body) = await client.patch(
        '/users/me/addresses/${mine['id']}',
        {'line': 'Otra calle'},
        as: 'uid-beto',
      );
      final (delete, _) = await client.delete(
        '/users/me/addresses/${mine['id']}',
        as: 'uid-beto',
      );

      expect(patch, 404);
      expect(body['message'], 'Dirección no encontrada');
      expect(delete, 404);
      expect(await list(as: 'uid-beto'), isEmpty);
    });

    test('la dirección del perfil pasa a Casa una sola vez', () async {
      await User.db.updateRow(session, ana.copyWith(address: 'Av. Brasil 100'));

      final first = await list();
      expect(first, [
        {
          'id': isA<String>(),
          'kind': 'home',
          'name': null,
          'line': 'Av. Brasil 100',
          'details': null,
          'reference': null,
          'latitude': null,
          'longitude': null,
          'isDefault': true,
        },
      ]);
      expect((await User.db.findById(session, ana.id!))!.address, isNull);

      // Borrada, no vuelve.
      await client.delete(
        '/users/me/addresses/${(first.single as Map)['id']}',
        as: 'uid-ana',
      );
      expect(await list(), isEmpty);
    });
  });

  withServerpod(
    'Dos altas a la vez',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      test('dos altas a la vez con 9: una pasa y la otra es 409', () async {
        final session = sessionBuilder.build();
        final ana = await insertUser(session, 'uid-ana');
        const book = AddressBookService();
        for (var i = 0; i < 9; i++) {
          await book.create(
            session,
            ana,
            CustomerAddress(
              userId: ana.id!,
              kind: AddressKind.home,
              line: '$i',
            ),
          );
        }

        Future<Object?> create() => book
            .create(
              sessionBuilder.build(),
              ana,
              CustomerAddress(
                userId: ana.id!,
                kind: AddressKind.work,
                line: 'Otra',
              ),
            )
            .then<Object?>(
              (_) => 'ok',
              onError: (Object e) => e is ApiException ? e.message : e,
            );
        final results = await Future.wait([create(), create()]);

        expect(
          results,
          unorderedEquals([
            'ok',
            'Ya tienes 10 direcciones: borra una para agregar otra',
          ]),
        );
        expect(await CustomerAddress.db.count(session), 10);
      });
    },
  );
}
