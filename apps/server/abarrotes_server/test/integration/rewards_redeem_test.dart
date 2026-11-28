import 'package:abarrotes_server/src/common/http_json.dart';
import 'package:abarrotes_server/src/common/store_time.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_admin_service.dart';
import 'package:abarrotes_server/src/rewards/rewards_routes.dart';
import 'package:abarrotes_server/src/rewards/rewards_service.dart';
import 'package:abarrotes_server/src/staff/audit_log_repository.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/promotions_setup.dart';
import '../support/rewards_setup.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Lo que devuelve [work]: 'ok', o el mensaje de un [ApiException]. Un error
/// de la base (un 500) queda tal cual.
Future<Object?> _outcome(Future<Object?> Function() work) =>
    work().then<Object?>(
      (_) => 'ok',
      onError: (Object e) => e is ApiException ? e.message : e,
    );

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Canjear premios', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late RewardLedger ledger;
    late DateTime clock;
    late User ana;

    setUp(() async {
      session = sessionBuilder.build();
      clock = testNow;
      ledger = RewardLedger(now: () => clock);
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

    Future<ApiResult> redeem(RewardItem item, {bool emailVerified = true}) =>
        client.post(
          '/rewards/catalog/${item.id}/redeem',
          null,
          as: 'uid-ana',
          emailVerified: emailVerified,
        );

    Future<RewardAccount> accountOf(User user) => session.db.transaction(
      (transaction) =>
          ledger.account(session, user.id!, transaction: transaction),
    );

    test(
      'canjear descuenta los puntos, baja el stock y crea el vale con su vigencia',
      () async {
        await enableRewards(session);
        await givePoints(session, ledger, ana, 150);
        final item = await insertRewardItem(session, stock: 5);

        final (status, body) = await redeem(item);

        expect(status, 201);
        expect(body['code'], matches(RegExp(r'^[2-9A-HJ-NP-Z]{8}$')));
        expect(body['name'], 'S/ 10 menos');
        expect(body['type'], 'discountFixed');
        expect(body['amount'], '10');
        expect(body['pointsSpent'], 100);
        expect(body['status'], 'available');
        expect(body['expiresAt'], '2026-10-31T12:00:00.000Z');
        expect((await accountOf(ana)).balance, 50);
        expect((await RewardItem.db.findById(session, item.id!))!.stock, 4);
        final redeemed = await RewardPointEntry.db.findFirstRow(
          session,
          where: (entry) => entry.kind.equals(RewardEntryKind.redeemed),
        );
        expect(redeemed!.points, -100);
        expect(redeemed.voucherId.toString(), body['id']);
      },
    );

    test('el catálogo dice cuánto falta', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 150);
      await insertRewardItem(session, name: 'Mandil', pointsCost: 500);
      await insertRewardItem(session, pointsCost: 100);
      await insertRewardItem(session, name: 'Apagado', active: false);
      await insertRewardItem(session, name: 'Agotado', stock: 0);

      final (status, body) = await client.get(
        '/rewards/catalog',
        as: 'uid-ana',
      );

      expect(status, 200);
      final byName = {for (final item in body as List) item['name']: item};
      expect(
        byName.keys,
        unorderedEquals(['S/ 10 menos', 'Mandil', 'Agotado']),
      );
      expect(byName['S/ 10 menos'], containsPair('missingPoints', 0));
      expect(byName['S/ 10 menos'], containsPair('available', true));
      expect(byName['Mandil'], containsPair('missingPoints', 350));
      expect(byName['Mandil'], containsPair('available', false));
      expect(byName['Agotado'], containsPair('soldOut', true));
      expect(byName['Agotado'], containsPair('available', false));
      // El más barato primero.
      expect(body.first['name'], isNot('Mandil'));
    });

    test('sin puntos suficientes, 409 con lo que falta', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 30);
      final item = await insertRewardItem(session);

      final (status, body) = await redeem(item);

      expect(status, 409);
      expect(body['message'], 'No te alcanzan los puntos: te faltan 70');
      expect(await RewardVoucher.db.count(session), 0);
    });

    test('un premio agotado no se canjea', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 150);
      final item = await insertRewardItem(session, stock: 0);

      final (status, body) = await redeem(item);

      expect(status, 409);
      expect(body['message'], 'Este premio se agotó');
    });

    test('un saldo vencido no se puede gastar', () async {
      await enableRewards(session, inactivityMonths: 12);
      await givePoints(session, ledger, ana, 150);
      final item = await insertRewardItem(session);
      clock = DateTime.utc(2027, 10, 2, 12);

      final (status, body) = await redeem(item);

      expect(status, 409);
      expect(body['message'], 'No te alcanzan los puntos: te faltan 100');
      final expired = await RewardPointEntry.db.find(
        session,
        where: (entry) => entry.kind.equals(RewardEntryKind.expired),
      );
      expect([for (final entry in expired) entry.points], [-150]);
      expect((await accountOf(ana)).balance, 0);
    });

    test('el límite por cliente no cuenta los anulados', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session, perCustomerLimit: 1);
      await insertVoucher(
        session,
        ana,
        item,
        code: 'ANULAD02',
        expiresAt: testNow.add(const Duration(days: 30)),
        status: RewardVoucherStatus.cancelled,
      );

      expect((await redeem(item)).$1, 201);
      final (status, body) = await redeem(item);

      expect(status, 409);
      expect(body['message'], 'Ya canjeaste este premio el máximo de veces');
    });

    test('el límite por cliente no cuenta los vencidos', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session, perCustomerLimit: 1);
      // Uno ya marcado como vencido y otro disponible que venció ayer (se
      // marca recién al mirarlo): ninguno de los dos cuenta.
      await insertVoucher(
        session,
        ana,
        item,
        code: 'VENCID01',
        expiresAt: testNow.subtract(const Duration(days: 3)),
        status: RewardVoucherStatus.expired,
      );
      await insertVoucher(
        session,
        ana,
        item,
        code: 'VENCID02',
        expiresAt: testNow.subtract(const Duration(days: 1)),
      );

      final (_, catalog) = await client.get('/rewards/catalog', as: 'uid-ana');
      expect(catalog.single['available'], isTrue);
      expect((await redeem(item)).$1, 201);
      // El vivo sí cuenta.
      final (status, body) = await redeem(item);
      expect(status, 409);
      expect(body['message'], 'Ya canjeaste este premio el máximo de veces');
    });

    test('el límite por cliente cuenta los usados', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session, perCustomerLimit: 1);
      await insertVoucher(
        session,
        ana,
        item,
        code: 'USADO001',
        expiresAt: testNow.add(const Duration(days: 30)),
        status: RewardVoucherStatus.used,
      );

      final (_, catalog) = await client.get('/rewards/catalog', as: 'uid-ana');
      expect(catalog.single['available'], isFalse);
      expect((await redeem(item)).$1, 409);
    });

    test('solo VIP', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session, vipOnly: true);

      final (_, catalog) = await client.get('/rewards/catalog', as: 'uid-ana');
      expect(catalog.single['vipOnly'], isTrue);
      expect(catalog.single['available'], isFalse);
      final (status, body) = await redeem(item);
      expect(status, 403);
      expect(body['message'], 'Este premio es solo para clientes VIP');

      final staff = await insertUser(session, 'uid-staff');
      await insertVips(session, staff, [ana.email]);
      expect((await redeem(item)).$1, 201);
    });

    test('fuera de fechas', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final today = storeDay(testNow);
      // Terminó ayer (el fin se guarda como el inicio del día siguiente).
      final ended = await insertRewardItem(
        session,
        name: 'Terminó',
        endDate: storeDayStart(today),
      );
      final later = await insertRewardItem(
        session,
        name: 'Empieza mañana',
        startDate: storeDayStart(addDays(today, 1)),
      );

      for (final item in [ended, later]) {
        final (status, body) = await redeem(item);
        expect(status, 400);
        expect(body['message'], 'Este premio no está disponible');
      }
      final (_, catalog) = await client.get('/rewards/catalog', as: 'uid-ana');
      expect(catalog, isEmpty);
    });

    test('con el módulo apagado no se canjea', () async {
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session);

      final (status, body) = await redeem(item);
      expect(status, 409);
      expect(body['message'], 'Las recompensas no están disponibles');
      final (_, catalog) = await client.get('/rewards/catalog', as: 'uid-ana');
      expect(catalog, isEmpty);
      expect(await RewardVoucher.db.count(session), 0);
    });

    test('sin el correo confirmado no se canjea', () async {
      await enableRewards(session);
      await givePoints(session, ledger, ana, 300);
      final item = await insertRewardItem(session);

      final (status, body) = await redeem(item, emailVerified: false);

      expect(status, 403);
      expect(body['message'], contains('Confirma tu correo'));
      expect(await RewardVoucher.db.count(session), 0);
    });

    test('un premio que no existe es 404', () async {
      await enableRewards(session);

      final (status, _) = await client.post(
        '/rewards/catalog/${const Uuid().v7obj()}/redeem',
        null,
        as: 'uid-ana',
      );

      expect(status, 404);
    });

    test('el vale vencido se ve vencido', () async {
      final item = await insertRewardItem(session);
      final old = await insertVoucher(
        session,
        ana,
        item,
        code: 'VENCID02',
        expiresAt: testNow.subtract(const Duration(days: 1)),
      );
      await insertVoucher(
        session,
        ana,
        item,
        code: 'VIGENT02',
        expiresAt: testNow.add(const Duration(days: 3)),
      );

      final (status, body) = await client.get(
        '/rewards/me/vouchers',
        as: 'uid-ana',
      );

      expect(status, 200);
      final byCode = {for (final v in body as List) v['code']: v['status']};
      expect(byCode, {'VIGENT02': 'available', 'VENCID02': 'expired'});
      // Los disponibles primero.
      expect(body.first['code'], 'VIGENT02');
      expect(
        (await RewardVoucher.db.findById(session, old.id!))!.status,
        RewardVoucherStatus.expired,
      );
      final (_, available) = await client.get(
        '/rewards/me/vouchers?status=available',
        as: 'uid-ana',
      );
      expect([for (final v in available as List) v['code']], ['VIGENT02']);
    });
  });

  // Sin rollback: cada sesión usa su propia conexión, como dos peticiones
  // reales. La base temporal de cada grupo se borra al terminar.
  withServerpod(
    'Dos canjes a la vez del mismo cliente',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      test(
        'dos canjes a la vez con saldo para uno: uno pasa y el otro es 409',
        () async {
          final session = sessionBuilder.build();
          final ledger = RewardLedger(now: () => testNow);
          final rewards = RewardsService(
            ledger: ledger,
            vips: const VipService(),
          );
          await enableRewards(session);
          final ana = await insertUser(session, 'uid-ana');
          await givePoints(session, ledger, ana, 150);
          final item = await insertRewardItem(session);

          Future<Object?> redeem() => _outcome(
            () => rewards.redeem(sessionBuilder.build(), ana, item.id!),
          );
          final results = await Future.wait([redeem(), redeem()]);

          expect(
            results,
            unorderedEquals(['ok', 'No te alcanzan los puntos: te faltan 50']),
          );
          expect(await RewardVoucher.db.count(session), 1);
          final account = await RewardAccount.db.findFirstRow(session);
          expect(account!.balance, 50);
        },
      );
    },
  );

  withServerpod(
    'Dos clientes por el último premio',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      test('dos clientes por el último premio: uno se lo lleva', () async {
        final session = sessionBuilder.build();
        final ledger = RewardLedger(now: () => testNow);
        final rewards = RewardsService(
          ledger: ledger,
          vips: const VipService(),
        );
        await enableRewards(session);
        final ana = await insertUser(session, 'uid-ana');
        final beto = await insertUser(session, 'uid-beto');
        await givePoints(session, ledger, ana, 150);
        await givePoints(session, ledger, beto, 150);
        final item = await insertRewardItem(session, stock: 1);

        final results = await Future.wait([
          for (final user in [ana, beto])
            _outcome(
              () => rewards.redeem(sessionBuilder.build(), user, item.id!),
            ),
        ]);

        expect(results, unorderedEquals(['ok', 'Este premio se agotó']));
        expect(await RewardVoucher.db.count(session), 1);
        expect((await RewardItem.db.findById(session, item.id!))!.stock, 0);
      });
    },
  );
}
