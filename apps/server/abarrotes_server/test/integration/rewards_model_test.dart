import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('El modelo de las recompensas', (sessionBuilder, _) {
    late Session session;

    setUp(() => session = sessionBuilder.build());

    Future<RewardAccount> account(User user, String code) =>
        RewardAccount.db.insertRow(
          session,
          RewardAccount(
            userId: user.id!,
            lastActivityAt: DateTime.utc(2026, 11, 13),
            referralCode: code,
          ),
        );

    Future<RewardPointEntry> entry(User user, {String? key}) =>
        RewardPointEntry.db.insertRow(
          session,
          RewardPointEntry(
            userId: user.id!,
            points: 20,
            kind: RewardEntryKind.earned,
            idempotencyKey: key,
          ),
        );

    test('la cuenta es una por cliente y su código, único', () async {
      final ana = await insertUser(session, 'uid-ana');
      final beto = await insertUser(session, 'uid-beto');
      await account(ana, 'K7M2XQ9P');

      expect(
        () => account(ana, 'A2B3C4D5'),
        throwsA(isA<DatabaseUniqueViolationException>()),
      );
      expect(
        () => account(beto, 'K7M2XQ9P'),
        throwsA(isA<DatabaseUniqueViolationException>()),
      );
    });

    test('un movimiento con la misma idempotencyKey no se repite', () async {
      final ana = await insertUser(session, 'uid-ana');

      await entry(ana, key: 'order:x');
      expect(
        () => entry(ana, key: 'order:x'),
        throwsA(isA<DatabaseUniqueViolationException>()),
      );

      // Sin clave (un ajuste, un vencimiento), se repiten sin problema.
      await entry(ana);
      await entry(ana);
      expect(await RewardPointEntry.db.count(session), 3);
    });

    test('no se borra un usuario con movimientos', () async {
      final ana = await insertUser(session, 'uid-ana');
      await entry(ana);

      // onDelete=Restrict: PostgreSQL responde restrict_violation (23001).
      expect(
        () => User.db.deleteRow(session, ana),
        throwsA(
          isA<DatabaseQueryException>().having((e) => e.code, 'code', '23001'),
        ),
      );
    });

    test('la configuración arranca apagada y sin multiplicar', () {
      final settings = RewardSettings();

      expect(settings.enabled, isFalse);
      expect(settings.vipMultiplierPercent, 100);
      expect(settings.pointsName, 'puntos');
    });

    test('"nunca vence" se puede guardar', () async {
      final saved = await RewardSettings.db.insertRow(
        session,
        RewardSettings(inactivityMonths: null),
      );

      expect(
        (await RewardSettings.db.findById(
          session,
          saved.id!,
        ))!.inactivityMonths,
        isNull,
      );
    });
  });
}
