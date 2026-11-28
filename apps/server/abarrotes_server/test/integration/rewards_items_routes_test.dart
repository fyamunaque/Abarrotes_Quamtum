import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_admin_service.dart';
import 'package:abarrotes_server/src/rewards/rewards_routes.dart';
import 'package:abarrotes_server/src/rewards/rewards_service.dart';
import 'package:abarrotes_server/src/staff/audit_log_repository.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:image/image.dart' as img;
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/rewards_setup.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('El catálogo y los vales en el panel', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late RewardLedger ledger;
    late User ana;
    late Product mayo;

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
            now: () => testNow,
          ),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-admin');
      await insertStaff(
        session,
        'uid-caja',
        permissions: {Permission.rewardsDeliver},
      );
      await insertStaff(
        session,
        'uid-ver',
        permissions: {Permission.rewardsView},
      );
      ana = await insertUser(session, 'uid-ana');
      final groceries = await Category.db.insertRow(
        session,
        Category(name: 'Abarrotes'),
      );
      mayo = await Product.db.insertRow(
        session,
        Product(
          name: 'Mayonesa 1 kg',
          sku: 'MAYO',
          priceCents: 1590,
          categoryId: groceries.id!,
          currentStock: 10,
        ),
      );
    });

    Future<ApiResult> create(Map<String, Object?> item) =>
        client.post('/rewards/items', item, as: 'uid-admin');

    test('un premio de cada tipo', () async {
      final (fixedStatus, fixed) = await create({
        'type': 'discountFixed',
        'name': 'S/ 10 menos',
        'pointsCost': 100,
        'amount': 10,
        'minPurchase': 50,
        'voucherValidityDays': 30,
      });
      expect(fixedStatus, 201);
      expect(fixed['amount'], '10');
      expect(fixed['minPurchase'], '50');
      expect(fixed['active'], isTrue);
      expect(fixed['redeemed'], 0);

      final (_, percent) = await create({
        'type': 'discountPercent',
        'name': '10 % menos',
        'pointsCost': 200,
        'percent': 10,
        'maxDiscount': 15,
        'voucherValidityDays': 15,
      });
      expect(percent['percent'], 10);
      expect(percent['maxDiscount'], '15');

      final (_, free) = await create({
        'type': 'freeProduct',
        'name': 'Mayonesa gratis',
        'pointsCost': 150,
        'productId': mayo.id.toString(),
        'quantity': 1,
        'voucherValidityDays': 30,
      });
      expect(free['productId'], mayo.id.toString());
      expect(free['productName'], 'Mayonesa 1 kg');
      expect(free['quantity'], 1);

      final (_, prize) = await create({
        'type': 'inStorePrize',
        'name': "Mandil Neil's",
        'description': 'De tela, con el logo',
        'pointsCost': 300,
        'stock': 20,
        'perCustomerLimit': 1,
        'vipOnly': true,
        'startDate': '2026-10-01',
        'endDate': '2026-12-31',
        'voucherValidityDays': 60,
      });
      expect(prize['stock'], 20);
      expect(prize['perCustomerLimit'], 1);
      expect(prize['vipOnly'], isTrue);
      expect(prize['startDate'], '2026-10-01');
      expect(prize['endDate'], '2026-12-31');

      final (status, list) = await client.get(
        '/rewards/items',
        as: 'uid-ver',
      );
      expect(status, 200);
      expect((list as List).length, 4);

      final (patchStatus, patched) = await client.patch(
        '/rewards/items/${fixed['id']}',
        {'pointsCost': 120, 'active': false, 'minPurchase': null},
        as: 'uid-admin',
      );
      expect(patchStatus, 200);
      expect(patched['pointsCost'], 120);
      expect(patched['active'], isFalse);
      expect(patched['minPurchase'], isNull);
      expect(patched['amount'], '10');
      expect(
        await AuditLog.db.count(
          session,
          where: (log) => log.action.equals(AuditAction.rewardItemChanged),
        ),
        5,
      );
    });

    test('los campos de otro tipo son 400', () async {
      final (otherType, body) = await create({
        'type': 'discountFixed',
        'name': 'S/ 10 menos',
        'pointsCost': 100,
        'amount': 10,
        'percent': 10,
        'voucherValidityDays': 30,
      });
      expect(otherType, 400);
      expect(body['message'].toString(), contains('percent'));

      final (missing, missingBody) = await create({
        'type': 'freeProduct',
        'name': 'Gratis',
        'pointsCost': 100,
        'voucherValidityDays': 30,
      });
      expect(missing, 400);
      expect(
        missingBody['message'],
        contains('Un producto gratis pide productId y quantity'),
      );

      final (unknown, unknownBody) = await create({
        'type': 'freeProduct',
        'name': 'Gratis',
        'pointsCost': 100,
        'productId': const Uuid().v7obj().toString(),
        'quantity': 1,
        'voucherValidityDays': 30,
      });
      expect(unknown, 400);
      expect(unknownBody['message'], 'Ese producto no existe');

      final (noDays, _) = await create({
        'type': 'inStorePrize',
        'name': 'Mandil',
        'pointsCost': 100,
      });
      expect(noDays, 400);

      final item = await insertRewardItem(session);
      final (patch, _) = await client.patch('/rewards/items/${item.id}', {
        'productId': mayo.id.toString(),
      }, as: 'uid-admin');
      expect(patch, 400);
    });

    group('la foto', () {
      final photo = img.encodePng(
        img.Image(width: 1600, height: 800)..clear(img.ColorRgb8(200, 40, 30)),
      );

      test('por URL al crear, o subida después', () async {
        final (_, created) = await create({
          'type': 'inStorePrize',
          'name': 'Mandil',
          'pointsCost': 300,
          'voucherValidityDays': 30,
          'imageUrl': 'https://example.com/mandil.jpg',
        });
        expect(created['imageUrl'], 'https://example.com/mandil.jpg');

        final (status, uploaded) = await client.putBytes(
          '/rewards/items/${created['id']}/image',
          photo,
          as: 'uid-admin',
        );
        expect(status, 200);
        final url = uploaded['imageUrl'] as String;
        expect(url, startsWith('/images/rewards/${created['id']}/'));
        final response = await client.getRaw(url);
        expect(response.statusCode, 200);
        expect(response.headers['content-type'], startsWith('image/jpeg'));
        final served = img.decodeJpg(response.bodyBytes)!;
        expect((served.width, served.height), (800, 400));

        // El formulario reenvía la foto que ya tiene: queda igual.
        final (same, kept) = await client.patch(
          '/rewards/items/${created['id']}',
          {'imageUrl': url, 'name': 'Mandil rojo'},
          as: 'uid-admin',
        );
        expect(same, 200);
        expect(kept['imageUrl'], url);

        final (_, removed) = await client.delete(
          '/rewards/items/${created['id']}/image',
          as: 'uid-admin',
        );
        expect(removed['imageUrl'], isNull);
        expect((await client.getRaw(url)).statusCode, 404);
      });

      test('al crear no vale la ruta de una foto subida', () async {
        final (status, _) = await create({
          'type': 'inStorePrize',
          'name': 'Mandil',
          'pointsCost': 300,
          'voucherValidityDays': 30,
          'imageUrl': '/images/rewards/x/0123456789abcdef.jpg',
        });

        expect(status, 400);
      });
    });

    group('entregar y anular', () {
      late RewardItem mandil;

      setUp(() async {
        mandil = await insertRewardItem(
          session,
          name: "Mandil Neil's",
          type: RewardItemType.inStorePrize,
          pointsCost: 300,
          amountCents: null,
        );
      });

      Future<RewardVoucher> voucherOf(
        RewardItem item, {
        String code = 'K7M2XQ9P',
      }) => insertVoucher(
        session,
        ana,
        item,
        code: code,
        expiresAt: testNow.add(const Duration(days: 30)),
      );

      test('entregar con el código normalizado', () async {
        final voucher = await voucherOf(mandil);

        final (status, found) = await client.get(
          '/rewards/vouchers/by-code/${Uri.encodeComponent(' k7m2 xq9p ')}',
          as: 'uid-caja',
        );
        expect(status, 200);
        expect(found['id'], voucher.id.toString());
        expect(found['name'], "Mandil Neil's");
        expect(found['status'], 'available');
        expect(found['customer']['email'], ana.email);

        final (delivered, body) = await client.post(
          '/rewards/vouchers/${voucher.id}/deliver',
          null,
          as: 'uid-caja',
        );
        expect(delivered, 200);
        expect(body['status'], 'used');
        expect(body['deliveredByEmail'], 'uid-caja@tienda.pe');
        expect(body['usedAt'], testNow.toIso8601String());
        expect(
          await AuditLog.db.count(
            session,
            where: (log) =>
                log.action.equals(AuditAction.rewardVoucherDelivered),
          ),
          1,
        );
      });

      test('un código que no existe es 404', () async {
        final (status, _) = await client.get(
          '/rewards/vouchers/by-code/ZZZZZZZZ',
          as: 'uid-caja',
        );

        expect(status, 404);
      });

      test('entregar un vale de descuento es 400', () async {
        final voucher = await voucherOf(await insertRewardItem(session));

        final (status, body) = await client.post(
          '/rewards/vouchers/${voucher.id}/deliver',
          null,
          as: 'uid-caja',
        );

        expect(status, 400);
        expect(
          body['message'],
          'Este vale se usa en un pedido: no se entrega en la tienda',
        );
      });

      test('entregar dos veces es 409', () async {
        final voucher = await voucherOf(mandil);
        final path = '/rewards/vouchers/${voucher.id}/deliver';
        expect((await client.post(path, null, as: 'uid-caja')).$1, 200);

        final (status, body) = await client.post(path, null, as: 'uid-caja');

        expect(status, 409);
        expect(body['message'], 'Este vale ya se usó');
      });

      test('anular devuelve los puntos', () async {
        await givePoints(session, ledger, ana, 50);
        final voucher = await voucherOf(mandil);
        final path = '/rewards/vouchers/${voucher.id}/cancel';

        final (short, _) = await client.post(path, {
          'reason': 'No',
        }, as: 'uid-admin');
        expect(short, 400);

        final (status, body) = await client.post(path, {
          'reason': 'Lo pidió el cliente',
        }, as: 'uid-admin');
        expect(status, 200);
        expect(body['status'], 'cancelled');
        expect(body['cancelReason'], 'Lo pidió el cliente');
        final refund = await RewardPointEntry.db.findFirstRow(
          session,
          where: (entry) => entry.kind.equals(RewardEntryKind.refunded),
        );
        expect(refund!.points, 300);
        expect(refund.voucherId, voucher.id);
        expect(refund.staffEmail, 'uid-admin@tienda.pe');
        final account = await RewardAccount.db.findFirstRow(session);
        expect(account!.balance, 350);
        expect(
          await AuditLog.db.count(
            session,
            where: (log) =>
                log.action.equals(AuditAction.rewardVoucherCancelled),
          ),
          1,
        );

        final (again, againBody) = await client.post(path, {
          'reason': 'Lo pidió el cliente',
        }, as: 'uid-admin');
        expect(again, 409);
        expect(againBody['message'], 'Solo se anula un vale disponible');
      });

      test('los permisos', () async {
        final voucher = await voucherOf(mandil);

        expect((await client.get('/rewards/items', as: 'uid-caja')).$1, 403);
        expect(
          (await client.post('/rewards/vouchers/${voucher.id}/cancel', {
            'reason': 'Lo pidió el cliente',
          }, as: 'uid-caja')).$1,
          403,
        );
        expect(
          (await client.get(
            '/rewards/vouchers/by-code/K7M2XQ9P',
            as: 'uid-ver',
          )).$1,
          403,
        );
        expect(
          (await client.post('/rewards/items', {
            'type': 'inStorePrize',
            'name': 'Mandil',
            'pointsCost': 300,
            'voucherValidityDays': 30,
          }, as: 'uid-ver')).$1,
          403,
        );
      });

      test(
        'el cliente trae sus vales; el resumen, los disponibles y los más canjeados',
        () async {
          final ten = await insertRewardItem(session);
          await voucherOf(mandil);
          await voucherOf(ten, code: 'A2B3C4D5');
          await voucherOf(ten, code: 'E6F7G8H9');

          final (_, customer) = await client.get(
            '/rewards/customers/${ana.id}',
            as: 'uid-ver',
          );
          expect(
            [for (final v in customer['vouchers'] as List) v['code']],
            unorderedEquals(['K7M2XQ9P', 'A2B3C4D5', 'E6F7G8H9']),
          );

          final (_, summary) = await client.get(
            '/rewards/summary',
            as: 'uid-ver',
          );
          expect(summary['availableVouchers'], 3);
          expect(summary['topItems'], [
            {'id': ten.id.toString(), 'name': 'S/ 10 menos', 'redeemed': 2},
            {
              'id': mandil.id.toString(),
              'name': "Mandil Neil's",
              'redeemed': 1,
            },
          ]);
          final (_, items) = await client.get('/rewards/items', as: 'uid-ver');
          final byName = {for (final i in items as List) i['name']: i};
          expect(byName['S/ 10 menos']['redeemed'], 2);
        },
      );
    });
  });
}
