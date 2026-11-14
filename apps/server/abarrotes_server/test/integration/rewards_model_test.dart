import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' hide Order;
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

    Future<RewardItem> item() => RewardItem.db.insertRow(
      session,
      RewardItem(
        name: 'S/ 10 menos',
        type: RewardItemType.discountFixed,
        pointsCost: 100,
        amountCents: 1000,
        voucherValidityDays: 30,
      ),
    );

    Future<RewardVoucher> voucher(User user, RewardItem item, String code) =>
        RewardVoucher.db.insertRow(
          session,
          RewardVoucher(
            code: code,
            userId: user.id!,
            itemId: item.id!,
            name: item.name,
            type: item.type,
            amountCents: item.amountCents,
            pointsSpent: item.pointsCost,
            expiresAt: DateTime.utc(2026, 12, 13),
          ),
        );

    test('el código de un vale es único', () async {
      final ana = await insertUser(session, 'uid-ana');
      final prize = await item();
      final first = await voucher(ana, prize, 'V4L3C0D3');

      expect(first.status, RewardVoucherStatus.available);
      expect(
        () => voucher(ana, prize, 'V4L3C0D3'),
        throwsA(isA<DatabaseUniqueViolationException>()),
      );
    });

    test('no se borra un premio con vales', () async {
      final ana = await insertUser(session, 'uid-ana');
      final prize = await item();
      await voucher(ana, prize, 'V4L3C0D3');

      expect(
        () => RewardItem.db.deleteRow(session, prize),
        throwsA(
          isA<DatabaseQueryException>().having((e) => e.code, 'code', '23001'),
        ),
      );
    });

    test('un pedido arranca sin vale y una línea, sin ser de un premio', () {
      final order = Order(totalCents: 1000, customerId: const Uuid().v7obj());
      final line = OrderItem(
        quantity: 1,
        unitPriceCents: 0,
        orderId: const Uuid().v7obj(),
        productId: const Uuid().v7obj(),
      );

      expect(order.rewardDiscountCents, 0);
      expect(order.rewardVoucherName, isNull);
      expect(line.fromReward, isFalse);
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
