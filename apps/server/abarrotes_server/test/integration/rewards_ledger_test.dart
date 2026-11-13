import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('El libro de puntos', (sessionBuilder, _) {
    late Session session;
    late DateTime now;
    late RewardLedger ledger;
    late User ana;

    setUp(() async {
      session = sessionBuilder.build();
      now = DateTime.utc(2026, 11, 13, 15);
      ledger = RewardLedger(now: () => now);
      ana = await insertUser(session, 'uid-ana');
    });

    Future<void> configure({bool enabled = true, int? months = 12}) async {
      await RewardSettings.db.insertRow(
        session,
        RewardSettings(enabled: enabled).copyWith(inactivityMonths: months),
      );
    }

    Future<int> credit(int points, {String? key}) => session.db.transaction(
      (transaction) => ledger.credit(
        session,
        userId: ana.id!,
        points: points,
        kind: RewardEntryKind.earned,
        idempotencyKey: key,
        transaction: transaction,
      ),
    );

    Future<RewardAccount> account() => session.db.transaction(
      (transaction) =>
          ledger.account(session, ana.id!, transaction: transaction),
    );

    test('sin configuración guardada: apagada y 12 meses', () async {
      final settings = await ledger.settings(session);

      expect(settings.enabled, isFalse);
      expect(settings.inactivityMonths, 12);
      expect(await RewardSettings.db.count(session), 0);
    });

    test('la cuenta se crea la primera vez, con su código', () async {
      final first = await account();
      final second = await account();

      expect(second.id, first.id);
      expect(first.balance, 0);
      expect(first.referralCode, matches(RegExp(r'^[2-9A-HJ-NP-Z]{8}$')));
      expect(await RewardAccount.db.count(session), 1);
    });

    test('acreditar mueve el saldo y la actividad', () async {
      await configure();
      await account();
      now = now.add(const Duration(days: 3));

      expect(await credit(20), 20);

      final after = await account();
      expect(after.balance, 20);
      expect(after.lastActivityAt, now);
    });

    test('la misma idempotencyKey acredita una sola vez', () async {
      await configure();

      expect(await credit(20, key: 'order:1'), 20);
      expect(await credit(20, key: 'order:1'), 0);

      expect((await account()).balance, 20);
      expect(await RewardPointEntry.db.count(session), 1);
    });

    test('pasados N meses sin actividad, vence todo el saldo', () async {
      await configure(months: 12);
      await credit(150);
      final lastActivity = now;

      now = DateTime.utc(2027, 11, 13, 14);
      expect((await account()).balance, 150, reason: 'todavía no vence');

      now = DateTime.utc(2027, 11, 13, 16);
      final expired = await account();

      expect(expired.balance, 0);
      expect(expired.lastActivityAt, lastActivity);
      final entries = await RewardPointEntry.db.find(
        session,
        orderBy: (entry) => entry.createdAt,
      );
      expect(
        [for (final entry in entries) (entry.kind, entry.points)],
        [(RewardEntryKind.earned, 150), (RewardEntryKind.expired, -150)],
      );
      // Leer otra vez no vuelve a vencer nada.
      await account();
      expect(await RewardPointEntry.db.count(session), 2);
    });

    test('sin inactivityMonths no vence nunca', () async {
      await configure(months: null);
      await credit(150);

      now = DateTime.utc(2036, 1, 1);

      expect((await account()).balance, 150);
    });

    test('con el módulo apagado el saldo no vence', () async {
      await configure(enabled: false);
      await credit(150);

      now = DateTime.utc(2030, 1, 1);

      expect((await account()).balance, 150);
    });

    test('expiresAt es lastActivityAt más N meses', () async {
      final settings = RewardSettings(enabled: true, inactivityMonths: 12);
      RewardAccount at(DateTime lastActivity) => RewardAccount(
        userId: ana.id!,
        lastActivityAt: lastActivity,
        referralCode: 'K7M2XQ9P',
        balance: 10,
      );

      expect(
        ledger.expiresAt(at(DateTime.utc(2026, 11, 13, 15)), settings),
        DateTime.utc(2027, 11, 13, 15),
      );
      // Del 31 de enero, un mes después es el último día de febrero.
      expect(
        ledger.expiresAt(
          at(DateTime.utc(2026, 1, 31, 12)),
          settings.copyWith(inactivityMonths: 1),
        ),
        DateTime.utc(2026, 2, 28, 12),
      );
      expect(
        ledger.expiresAt(
          at(DateTime.utc(2026, 1, 31)),
          settings.copyWith(inactivityMonths: null),
        ),
        isNull,
      );
      // Sin saldo no hay nada que venza.
      expect(
        ledger.expiresAt(
          at(DateTime.utc(2026, 1, 31)).copyWith(balance: 0),
          settings,
        ),
        isNull,
      );
    });
  });
}
