// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_admin_service.dart';
import 'package:abarrotes_server/src/rewards/rewards_routes.dart';
import 'package:abarrotes_server/src/rewards/rewards_service.dart';
import 'package:abarrotes_server/src/staff/audit_log_repository.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Las recompensas del cliente', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late RewardLedger ledger;
    late User ana;

    setUp(() async {
      session = sessionBuilder.build();
      ledger = RewardLedger(now: () => testNow);
      final server = await serveRoutes(
        () => session,
        rewardsRoutes(
          RewardsService(ledger: ledger, vips: const VipService()),
          testGuards(google),
          admin: RewardsAdminService(
            ledger: ledger,
            audit: const DbAuditLogRepository(),
          ),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      ana = await insertUser(session, 'uid-ana');
    });

    Future<void> enable() => RewardSettings.db
        .insertRow(
          session,
          RewardSettings(
            enabled: true,
            inactivityMonths: 12,
            pointsName: "puntos Neil's",
          ),
        )
        .then((_) {});

    Future<void> credit(User user, int points, {UuidValue? orderId}) =>
        session.db.transaction(
          (transaction) => ledger.credit(
            session,
            userId: user.id!,
            points: points,
            kind: RewardEntryKind.earned,
            orderId: orderId,
            transaction: transaction,
          ),
        );

    Future<RewardAccount> accountOf(User user) => session.db.transaction(
      (transaction) =>
          ledger.account(session, user.id!, transaction: transaction),
    );

    test('GET /rewards/me trae el saldo, el vencimiento y el código', () async {
      await enable();
      await credit(ana, 120);

      final (status, body) = await client.get('/rewards/me', as: 'uid-ana');

      expect(status, 200);
      expect(body['enabled'], isTrue);
      expect(body['pointsName'], "puntos Neil's");
      expect(body['balance'], 120);
      expect(body['expiresAt'], '2027-10-01T12:00:00.000Z');
      expect(body['referralCode'], matches(RegExp(r'^[2-9A-HJ-NP-Z]{8}$')));
      expect(body['canSetReferrer'], isTrue);
      expect(body['vipMultiplier'], isNull);
    });

    test('con el módulo apagado dice enabled false', () async {
      final (status, body) = await client.get('/rewards/me', as: 'uid-ana');

      expect(status, 200);
      expect(body['enabled'], isFalse);
      expect(body['balance'], 0);
    });

    test('sin cuenta es 401', () async {
      expect((await client.get('/rewards/me')).$1, 401);
    });

    test('abrir Mis recompensas da el hito de cuenta completa', () async {
      await enable();
      await RewardRule.db.insertRow(
        session,
        RewardRule(
          name: 'Cuenta completa',
          type: RewardRuleType.milestone,
          milestone: RewardMilestone.profileComplete,
          points: 40,
        ),
      );
      await User.db.updateRow(
        session,
        ana.copyWith(phone: '987654321', dni: '12345678'),
      );

      final (_, body) = await client.get('/rewards/me', as: 'uid-ana');

      expect(body['balance'], 40);
    });

    test('el historial de a 20, el más nuevo primero', () async {
      await enable();
      final order = await Order.db.insertRow(
        session,
        Order(
          number: 1024,
          totalCents: 4900,
          deliveryAddress: 'Av. Arequipa 123',
          customerId: ana.id!,
        ),
      );
      // Cada uno un segundo después del anterior: el orden no depende de
      // dos ids creados en el mismo milisegundo.
      for (var i = 1; i <= 25; i++) {
        await RewardPointEntry.db.insertRow(
          session,
          RewardPointEntry(
            userId: ana.id!,
            points: i,
            kind: RewardEntryKind.earned,
            orderId: i == 25 ? order.id : null,
            createdAt: testNow.add(Duration(seconds: i)),
          ),
        );
      }

      final (status, body) = await client.get(
        '/rewards/me/entries',
        as: 'uid-ana',
      );

      expect(status, 200);
      final data = body['data'] as List;
      expect(data, hasLength(20));
      expect(data.first['points'], 25);
      expect(data.first['kind'], 'earned');
      expect(data.first['orderNumber'], 1024);
      expect(body['meta']['total'], 25);

      final (_, second) = await client.get(
        '/rewards/me/entries?page=2',
        as: 'uid-ana',
      );
      expect(
        [for (final e in second['data'] as List) e['points']],
        [
          5,
          4,
          3,
          2,
          1,
        ],
      );
    });

    group('quién te invitó', () {
      late User beto;
      late String betoCode;

      setUp(() async {
        await enable();
        beto = await insertUser(session, 'uid-beto');
        betoCode = (await accountOf(beto)).referralCode;
      });

      test('registrar el código de quien te invitó', () async {
        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': ' ${betoCode.toLowerCase()} ',
        }, as: 'uid-ana');

        expect(status, 200);
        expect(body['canSetReferrer'], isFalse);
        expect((await accountOf(ana)).referredByUserId, beto.id);
      });

      test('un código que no existe es 400', () async {
        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': 'ZZZZ2222',
        }, as: 'uid-ana');

        expect((status, body['message']), (400, 'Ese código no existe'));
      });

      test('tu propio código es 400', () async {
        final mine = (await accountOf(ana)).referralCode;

        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': mine,
        }, as: 'uid-ana');

        expect(
          (status, body['message']),
          (400, 'No puedes usar tu propio código'),
        );
      });

      test('si ya tienes quien te invitó es 409', () async {
        await client.post('/rewards/me/referrer', {
          'code': betoCode,
        }, as: 'uid-ana');
        final carla = await insertUser(session, 'uid-carla');

        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': (await accountOf(carla)).referralCode,
        }, as: 'uid-ana');

        expect(
          (status, body['message']),
          (409, 'Ya tienes quien te invitó'),
        );
      });

      test('con un pedido hecho es 409', () async {
        await Order.db.insertRow(
          session,
          Order(
            totalCents: 4900,
            deliveryAddress: 'Av. Arequipa 123',
            customerId: ana.id!,
          ),
        );

        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': betoCode,
        }, as: 'uid-ana');

        expect(
          (status, body['message']),
          (409, 'El código solo se puede usar antes de tu primer pedido'),
        );
      });

      test('dos personas no se pueden invitar entre sí', () async {
        final anaCode = (await accountOf(ana)).referralCode;
        await client.post('/rewards/me/referrer', {
          'code': anaCode,
        }, as: 'uid-beto');

        final (status, body) = await client.post('/rewards/me/referrer', {
          'code': betoCode,
        }, as: 'uid-ana');

        expect(
          (status, body['message']),
          (400, 'No pueden invitarse el uno al otro'),
        );
      });
    });
  });
}
