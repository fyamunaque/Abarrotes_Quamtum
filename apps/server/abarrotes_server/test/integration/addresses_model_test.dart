import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('El modelo de las direcciones', (sessionBuilder, _) {
    late Session session;

    setUp(() => session = sessionBuilder.build());

    Future<CustomerAddress> home(User user) => CustomerAddress.db.insertRow(
      session,
      CustomerAddress(
        userId: user.id!,
        kind: AddressKind.home,
        line: 'Av. Arequipa 1234, Lince',
        details: 'Dpto 402',
        reference: 'Frente al parque',
        latitude: -12.0853,
        longitude: -77.0346,
        isDefault: true,
      ),
    );

    test('una dirección se guarda con su ubicación', () async {
      final ana = await insertUser(session, 'uid-ana');
      final saved = await home(ana);

      final read = (await CustomerAddress.db.findById(session, saved.id!))!;
      expect(read.kind, AddressKind.home);
      expect(read.line, 'Av. Arequipa 1234, Lince');
      expect(read.details, 'Dpto 402');
      expect((read.latitude, read.longitude), (-12.0853, -77.0346));
      expect(read.isDefault, isTrue);
    });

    test('no se borra un usuario con direcciones', () async {
      final ana = await insertUser(session, 'uid-ana');
      await home(ana);

      expect(
        () => User.db.deleteRow(session, ana),
        throwsA(
          isA<DatabaseQueryException>().having((e) => e.code, 'code', '23001'),
        ),
      );
    });

    test('un pedido y la tienda arrancan sin ubicación', () {
      final settings = StoreSettings(name: 'Tienda', address: 'Av. 1');

      expect((settings.latitude, settings.longitude), (null, null));
    });
  });
}
