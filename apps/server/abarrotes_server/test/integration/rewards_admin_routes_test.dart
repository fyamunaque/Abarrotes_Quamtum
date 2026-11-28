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
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Las recompensas en el panel', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late User ana;
    late Product rice;
    late Category groceries;

    setUp(() async {
      session = sessionBuilder.build();
      final ledger = RewardLedger(now: () => testNow);
      final server = await serveRoutes(
        () => session,
        rewardsRoutes(
          RewardsService(ledger: ledger, vips: const VipService()),
          testGuards(google),
          admin: RewardsAdminService(
            ledger: ledger,
            audit: const DbAuditLogRepository(),
            now: () => testNow,
          ),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-admin');
      await insertStaff(
        session,
        'uid-encargado',
        permissions: {Permission.rewardsView},
      );
      ana = await insertUser(session, 'uid-ana');
      groceries = await Category.db.insertRow(
        session,
        Category(name: 'Abarrotes'),
      );
      rice = await Product.db.insertRow(
        session,
        Product(
          name: 'Arroz',
          sku: 'ARROZ',
          priceCents: 2450,
          categoryId: groceries.id!,
        ),
      );
    });

    Future<ApiResult> createRule(Map<String, Object?> body) =>
        client.post('/rewards/rules', body, as: 'uid-admin');

    group('la configuración', () {
      test('ver los valores por defecto y guardarla', () async {
        final (_, defaults) = await client.get(
          '/rewards/settings',
          as: 'uid-admin',
        );
        expect(defaults, {
          'enabled': false,
          'inactivityMonths': 12,
          'vipMultiplierPercent': 100,
          'pointsName': 'puntos',
        });

        final (status, saved) = await client.patch('/rewards/settings', {
          'enabled': true,
          'inactivityMonths': null,
          'vipMultiplierPercent': 150,
          'pointsName': "puntos Neil's",
        }, as: 'uid-admin');

        expect(status, 200);
        expect(saved, {
          'enabled': true,
          'inactivityMonths': null,
          'vipMultiplierPercent': 150,
          'pointsName': "puntos Neil's",
        });
        final (_, again) = await client.get(
          '/rewards/settings',
          as: 'uid-admin',
        );
        expect(again['inactivityMonths'], isNull);
        expect(
          await AuditLog.db.count(
            session,
            where: (log) =>
                log.action.equals(AuditAction.rewardSettingsUpdated),
          ),
          1,
        );
      });

      test('valida los rangos', () async {
        final (status, body) = await client.patch('/rewards/settings', {
          'inactivityMonths': 0,
          'vipMultiplierPercent': 50,
          'pointsName': '',
        }, as: 'uid-admin');

        expect(status, 400);
        expect(body['message'], [
          'inactivityMonths debe estar entre 1 y 60',
          'vipMultiplierPercent debe estar entre 100 y 500',
          'pointsName debe ser un texto no vacío',
        ]);
      });
    });

    group('las reglas', () {
      test('crea una de cada tipo', () async {
        final created = [
          await createRule({
            'name': '10 puntos por cada S/ 100',
            'type': 'purchase',
            'pointsPerStep': 10,
            'step': 100,
            'minPurchase': 50,
          }),
          await createRule({
            'name': 'Arroz +5',
            'type': 'productBonus',
            'productId': rice.id.toString(),
            'pointsPerUnit': 5,
          }),
          await createRule({
            'name': 'Abarrotes ×2',
            'type': 'categoryBonus',
            'categoryId': groceries.id.toString(),
            'pointsPerStep': 10,
            'step': 100,
          }),
          await createRule({
            'name': 'Diciembre doble',
            'type': 'campaign',
            'multiplierPercent': 200,
            'startDate': '2026-12-01',
            'endDate': '2026-12-31',
          }),
          await createRule({
            'name': 'Primer pedido',
            'type': 'milestone',
            'milestone': 'firstOrder',
            'points': 50,
          }),
          await createRule({
            'name': 'Referidos',
            'type': 'referral',
            'inviterPoints': 100,
            'inviteePoints': 60,
          }),
        ];

        expect([for (final (status, _) in created) status], everyElement(201));
        final purchase = created.first.$2;
        expect(purchase['step'], '100');
        expect(purchase['minPurchase'], '50');
        expect(purchase['active'], isTrue);
        expect(created[1].$2['productName'], 'Arroz');
        expect(created[2].$2['categoryName'], 'Abarrotes');
        expect(created[3].$2['startDate'], '2026-12-01');
        expect(created[3].$2['endDate'], '2026-12-31');
        final (_, list) = await client.get('/rewards/rules', as: 'uid-admin');
        expect(list, hasLength(6));
      });

      test('los campos de otro tipo son 400', () async {
        final (status, body) = await createRule({
          'name': 'Compras',
          'type': 'purchase',
          'pointsPerStep': 10,
          'step': 100,
          'pointsPerUnit': 5,
        });

        expect(status, 400);
        expect(body['message'], [
          'La propiedad pointsPerUnit no está permitida',
        ]);
      });

      test('un extra pide un solo modo: por unidad o por monto', () async {
        final (both, _) = await createRule({
          'name': 'Arroz',
          'type': 'productBonus',
          'productId': rice.id.toString(),
          'pointsPerUnit': 5,
          'pointsPerStep': 10,
          'step': 100,
        });
        final (none, _) = await createRule({
          'name': 'Arroz',
          'type': 'productBonus',
          'productId': rice.id.toString(),
        });

        expect((both, none), (400, 400));
      });

      test('la campaña pide sus fechas y un tipo desconocido es 400', () async {
        final (campaign, _) = await createRule({
          'name': 'Campaña',
          'type': 'campaign',
          'multiplierPercent': 200,
        });
        final (unknown, _) = await createRule({'name': 'X', 'type': 'otro'});

        expect((campaign, unknown), (400, 400));
      });

      test('editar una regla y apagarla; el tipo no cambia', () async {
        final (_, rule) = await createRule({
          'name': 'Compras',
          'type': 'purchase',
          'pointsPerStep': 10,
          'step': 100,
        });
        final path = '/rewards/rules/${rule['id']}';

        final (status, edited) = await client.patch(path, {
          'name': 'Compras de noviembre',
          'active': false,
          'pointsPerStep': 15,
          'minPurchase': null,
        }, as: 'uid-admin');
        final (typeStatus, _) = await client.patch(path, {
          'type': 'campaign',
        }, as: 'uid-admin');

        expect(status, 200);
        expect(edited['name'], 'Compras de noviembre');
        expect(edited['active'], isFalse);
        expect(edited['pointsPerStep'], 15);
        expect(edited['step'], '100');
        expect(typeStatus, 400);
      });

      test('borrar una regla usada es 409; sin usar, 204', () async {
        final (_, used) = await createRule({
          'name': 'Primer pedido',
          'type': 'milestone',
          'milestone': 'firstOrder',
          'points': 50,
        });
        final (_, unused) = await createRule({
          'name': 'Registro',
          'type': 'milestone',
          'milestone': 'signup',
          'points': 20,
        });
        await RewardPointEntry.db.insertRow(
          session,
          RewardPointEntry(
            userId: ana.id!,
            points: 50,
            kind: RewardEntryKind.earned,
            ruleId: UuidValue.fromString(used['id'] as String),
          ),
        );

        final (usedStatus, usedBody) = await client.delete(
          '/rewards/rules/${used['id']}',
          as: 'uid-admin',
        );
        final (unusedStatus, _) = await client.delete(
          '/rewards/rules/${unused['id']}',
          as: 'uid-admin',
        );

        expect(
          (usedStatus, usedBody['message']),
          (409, 'La regla ya dio puntos: apágala'),
        );
        expect(unusedStatus, 204);
      });
    });

    group('los clientes', () {
      test('dar y quitar puntos, con motivo y en la bitácora', () async {
        final path = '/rewards/customers/${ana.id}/adjustments';

        final (given, afterGive) = await client.post(path, {
          'points': 50,
          'reason': 'Reseña en Google',
        }, as: 'uid-admin');
        final (taken, afterTake) = await client.post(path, {
          'points': -20,
          'reason': 'Corrección',
        }, as: 'uid-admin');
        final (negative, negativeBody) = await client.post(path, {
          'points': -100,
          'reason': 'Quitar de más',
        }, as: 'uid-admin');
        final (zero, _) = await client.post(path, {
          'points': 0,
          'reason': 'Nada',
        }, as: 'uid-admin');
        final (short, _) = await client.post(path, {
          'points': 5,
          'reason': 'ok',
        }, as: 'uid-admin');

        expect((given, afterGive['balance']), (200, 50));
        expect((taken, afterTake['balance']), (200, 30));
        expect(
          (negative, negativeBody['message']),
          (409, 'El saldo no puede quedar negativo'),
        );
        expect((zero, short), (400, 400));
        final logs = await AuditLog.db.find(
          session,
          where: (log) => log.action.equals(AuditAction.rewardPointsAdjusted),
        );
        expect(logs, hasLength(2));
        expect(logs.first.targetEmail, ana.email);
        final entry = (afterTake['entries'] as List).first;
        expect(entry['reason'], 'Corrección');
        expect(entry['kind'], 'adjusted');
      });

      test('buscar clientes y ver uno', () async {
        await client.post('/rewards/customers/${ana.id}/adjustments', {
          'points': 50,
          'reason': 'Bienvenida',
        }, as: 'uid-admin');

        final (status, list) = await client.get(
          '/rewards/customers?search=uid-ana',
          as: 'uid-encargado',
        );
        final (_, detail) = await client.get(
          '/rewards/customers/${ana.id}',
          as: 'uid-encargado',
        );

        expect(status, 200);
        final row = (list['data'] as List).single;
        expect(row['email'], ana.email);
        expect(row['balance'], 50);
        expect(detail['balance'], 50);
        expect(detail['referralCode'], hasLength(8));
        expect(detail['entries'], hasLength(1));
      });
    });

    test('el resumen del mes', () async {
      final thisMonth = storeDayStart(startOfMonth(storeDay(testNow)));
      Future<void> entry(int points, RewardEntryKind kind, DateTime at) =>
          RewardPointEntry.db
              .insertRow(
                session,
                RewardPointEntry(
                  userId: ana.id!,
                  points: points,
                  kind: kind,
                  createdAt: at,
                ),
              )
              .then((_) {});

      await entry(100, RewardEntryKind.earned, testNow);
      await entry(-30, RewardEntryKind.redeemed, testNow);
      await entry(-10, RewardEntryKind.expired, testNow);
      await entry(5, RewardEntryKind.adjusted, testNow);
      await entry(-2, RewardEntryKind.adjusted, testNow);
      await entry(
        999,
        RewardEntryKind.earned,
        thisMonth.subtract(const Duration(minutes: 1)),
      );

      final (status, body) = await client.get(
        '/rewards/summary',
        as: 'uid-encargado',
      );

      expect(status, 200);
      expect(body, {
        'earned': 100,
        'redeemed': 30,
        'expired': 10,
        'adjusted': 3,
        'refunded': 0,
        'availableVouchers': 0,
        'topItems': <Object?>[],
      });
    });

    test('ver con rewards.view; cambiar pide rewards.manage', () async {
      expect(
        (await client.get('/rewards/settings', as: 'uid-encargado')).$1,
        200,
      );
      expect(
        (await client.patch('/rewards/settings', {
          'enabled': true,
        }, as: 'uid-encargado')).$1,
        403,
      );
      expect((await client.get('/rewards/settings', as: 'uid-ana')).$1, 403);
      expect(
        (await client.post('/rewards/customers/${ana.id}/adjustments', {
          'points': 50,
          'reason': 'Bienvenida',
        }, as: 'uid-encargado')).$1,
        403,
      );
    });
  });
}
