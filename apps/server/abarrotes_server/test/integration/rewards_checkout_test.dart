// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:abarrotes_server/src/common/http_json.dart';
import 'package:abarrotes_server/src/common/shopper.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/rewards/db_voucher_benefits.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_order_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_push.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/fake_push.dart';
import '../support/http_harness.dart';
import '../support/promotions_setup.dart';
import '../support/rewards_setup.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Los pedidos con las recompensas, como en `server.dart`, con el reloj
/// [now].
OrdersService _orders(RewardLedger ledger, DateTime Function() now) =>
    OrdersService(
      pricing: testPromotions(),
      events: RewardsOrderEvents(
        ledger: ledger,
        vips: const VipService(),
        push: RewardsPush(sender: FakePushSender(), run: (work) async {}),
      ),
      vouchers: DbVoucherBenefits(ledger: ledger),
      now: now,
    );

/// El arroz (S/ 24.50, 50 en stock) y la mayonesa (S/ 15.90, [mayoStock]).
Future<(Product, Product)> _products(
  Session session, {
  int mayoStock = 3,
}) async {
  final groceries = await Category.db.insertRow(
    session,
    Category(name: 'Abarrotes'),
  );
  final rice = await Product.db.insertRow(
    session,
    Product(
      name: 'Arroz',
      sku: 'ARROZ',
      priceCents: 2450,
      categoryId: groceries.id!,
      currentStock: 50,
    ),
  );
  final mayo = await Product.db.insertRow(
    session,
    Product(
      name: 'Mayonesa 1 kg',
      sku: 'MAYO',
      priceCents: 1590,
      categoryId: groceries.id!,
      currentStock: mayoStock,
    ),
  );
  return (rice, mayo);
}

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('El vale en el pedido', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late RewardLedger ledger;
    late OrdersService orders;
    late DateTime clock;
    late User ana;
    late User staff;
    late Product rice;
    late Product mayo;
    late RewardItem tenOff;
    late RewardItem freeMayo;

    setUp(() async {
      session = sessionBuilder.build();
      clock = testNow;
      ledger = RewardLedger(now: () => clock);
      orders = _orders(ledger, () => clock);
      final server = await serveRoutes(
        () => session,
        ordersRoutes(orders, testGuards(google), shoppers: testShoppers),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      staff = await insertStaff(session, 'uid-staff');
      ana = await completeProfile(
        session,
        await insertUser(session, 'uid-ana'),
      );
      (rice, mayo) = await _products(session);
      tenOff = await insertRewardItem(session, minPurchaseCents: 5000);
      freeMayo = await insertRewardItem(
        session,
        name: 'Mayonesa gratis',
        type: RewardItemType.freeProduct,
        pointsCost: 150,
        amountCents: null,
        productId: mayo.id,
        quantity: 1,
      );
    });

    Future<RewardVoucher> voucher(
      RewardItem item, {
      User? owner,
      String code = 'VALE2345',
      Duration validFor = const Duration(days: 30),
    }) => insertVoucher(
      session,
      owner ?? ana,
      item,
      code: code,
      expiresAt: testNow.add(validFor),
    );

    List<Map<String, Object>> rices(int quantity) => [
      {'productId': rice.id.toString(), 'quantity': quantity},
    ];

    Future<ApiResult> quote(int quantity, {RewardVoucher? using}) =>
        client.post('/orders/quote', {
          'items': rices(quantity),
          'voucherId': ?using?.id.toString(),
        }, as: 'uid-ana');

    Future<ApiResult> place(int quantity, {RewardVoucher? using}) =>
        client.post('/orders', {
          'deliveryAddress': 'Av. Arequipa 123',
          'items': rices(quantity),
          'voucherId': ?using?.id.toString(),
        }, as: 'uid-ana');

    Future<RewardVoucher> reload(RewardVoucher voucher) async =>
        (await RewardVoucher.db.findById(session, voucher.id!))!;

    Future<void> cancel(String orderId) => orders.changeStatus(
      session,
      UuidValue.withValidation(orderId),
      OrderStatus.cancelled,
      by: staff,
    );

    test(
      'la cotización ofrece los vales que sirven y aplica el elegido',
      () async {
        final ten = await voucher(tenOff);
        final free = await voucher(freeMayo, code: 'GRATIS23');

        // S/ 24.50: el de S/ 10 pide S/ 50 de compra mínima.
        final (_, small) = await quote(1, using: ten);
        expect(
          [for (final v in small['vouchers'] as List) v['id']],
          [
            free.id.toString(),
          ],
        );
        expect(small['voucher'], isNull);
        expect(small['total'], '24.5');
        expect(small['notices'], contains('Compra mínima S/ 50'));

        // S/ 73.50: sirven los dos, y se aplica el elegido.
        final (status, big) = await quote(3, using: ten);
        expect(status, 200);
        expect(
          [for (final v in big['vouchers'] as List) v['id']],
          unorderedEquals([ten.id.toString(), free.id.toString()]),
        );
        expect(big['voucher'], {
          'id': ten.id.toString(),
          'name': 'S/ 10 menos',
          'discount': '10',
        });
        expect(big['rewardDiscount'], '10');
        expect(big['discount'], '10');
        expect(big['total'], '63.5');
      },
    );

    test('pedir con un vale lo marca usado y descuenta', () async {
      final ten = await voucher(tenOff);

      final (status, body) = await place(3, using: ten);

      expect(status, 201);
      expect(body['subtotal'], '73.5');
      expect(body['discount'], '10');
      expect(body['rewardDiscount'], '10');
      expect(body['rewardVoucherName'], 'S/ 10 menos');
      expect(body['total'], '63.5');
      final used = await reload(ten);
      expect(used.status, RewardVoucherStatus.used);
      expect(used.orderId.toString(), body['id']);
      expect(used.usedAt, testNow);
      final order = await Order.db.findById(
        session,
        UuidValue.withValidation(body['id']),
      );
      expect(order!.rewardDiscountCents, 1000);
      expect(order.totalCents, 6350);
    });

    test('el producto gratis entra como regalo y baja el stock', () async {
      final free = await voucher(freeMayo);

      final (status, body) = await place(1, using: free);

      expect(status, 201);
      final gift = (body['items'] as List).singleWhere(
        (item) => item['productId'] == mayo.id.toString(),
      );
      expect(gift['isGift'], isTrue);
      expect(gift['fromReward'], isTrue);
      expect(gift['lineTotal'], '0');
      expect(gift['quantity'], 1);
      expect(body['total'], '24.5');
      expect(body['rewardVoucherName'], 'Mayonesa gratis');
      expect((await Product.db.findById(session, mayo.id!))!.currentStock, 2);
      expect((await reload(free)).status, RewardVoucherStatus.used);
    });

    test(
      'sin stock para el producto gratis, el vale no se aplica y sigue disponible',
      () async {
        await Product.db.updateRow(session, mayo.copyWith(currentStock: 0));
        final free = await voucher(freeMayo);

        final (_, quoted) = await quote(1, using: free);
        expect(quoted['vouchers'], isEmpty);
        expect(quoted['voucher'], isNull);

        final (status, body) = await place(1, using: free);
        expect(status, 201);
        expect(
          [for (final item in body['items'] as List) item['productId']],
          [rice.id.toString()],
        );
        expect(body['rewardVoucherName'], isNull);
        expect(
          body['notices'],
          contains(
            'Mayonesa 1 kg no tiene stock: tu vale sigue disponible',
          ),
        );
        expect((await reload(free)).status, RewardVoucherStatus.available);
      },
    );

    test('el vale de otro cliente es 400', () async {
      final beto = await insertUser(session, 'uid-beto');
      final his = await voucher(tenOff, owner: beto);

      final (status, body) = await place(3, using: his);

      expect(status, 400);
      expect(body['message'], 'Este vale no es de tu cuenta');
      expect(await Order.db.count(session), 0);
      expect((await reload(his)).status, RewardVoucherStatus.available);
    });

    test('bajo la compra mínima, pedir con el vale es 400', () async {
      final ten = await voucher(tenOff);

      final (status, body) = await place(1, using: ten);

      expect(status, 400);
      expect(body['message'], 'Compra mínima S/ 50');
      expect((await reload(ten)).status, RewardVoucherStatus.available);
    });

    test('un vale usado no sirve otra vez', () async {
      final ten = await voucher(tenOff);
      expect((await place(3, using: ten)).$1, 201);

      final (status, body) = await place(3, using: ten);

      expect(status, 400);
      expect(body['message'], 'Este vale ya se usó');
    });

    test('un vale vencido no sirve', () async {
      final ten = await voucher(tenOff, validFor: const Duration(days: 1));
      clock = testNow.add(const Duration(days: 2));

      final (status, body) = await place(3, using: ten);

      expect(status, 400);
      expect(body['message'], 'Este vale venció');
    });

    test('cancelar el pedido devuelve el vale', () async {
      final ten = await voucher(tenOff);
      final (_, body) = await place(3, using: ten);

      await cancel(body['id']);

      final back = await reload(ten);
      expect(back.status, RewardVoucherStatus.available);
      expect(back.orderId, isNull);
      expect(back.usedAt, isNull);
    });

    test('si ya venció, cancelar devuelve los puntos', () async {
      final ten = await voucher(tenOff, validFor: const Duration(days: 1));
      final (_, body) = await place(3, using: ten);
      clock = testNow.add(const Duration(days: 2));

      await cancel(body['id']);

      final back = await reload(ten);
      expect(back.status, RewardVoucherStatus.cancelled);
      final refund = await RewardPointEntry.db.findFirstRow(
        session,
        where: (entry) => entry.kind.equals(RewardEntryKind.refunded),
      );
      expect(refund!.points, 100);
      expect(refund.voucherId, ten.id);
      final account = await RewardAccount.db.findFirstRow(
        session,
        where: (account) => account.userId.equals(ana.id),
      );
      expect(account!.balance, 100);
    });

    test('con el módulo apagado, un vale ya dado sigue sirviendo', () async {
      // Sin configuración guardada: las recompensas están apagadas.
      final ten = await voucher(tenOff);

      final (status, body) = await place(3, using: ten);

      expect(status, 201);
      expect(body['total'], '63.5');
    });

    test('los puntos se calculan sobre lo pagado con el vale', () async {
      await enableRewards(session);
      await RewardRule.db.insertRow(
        session,
        RewardRule(
          name: '1 punto por sol',
          type: RewardRuleType.purchase,
          pointsPerStep: 1,
          stepCents: 100,
        ),
      );
      final ten = await voucher(tenOff);

      // S/ 122.50 − S/ 10 = S/ 112.50.
      final (_, quoted) = await quote(5, using: ten);
      expect(quoted['pointsEstimate'], 112);

      final (_, body) = await place(5, using: ten);
      final id = UuidValue.withValidation(body['id']);
      await orders.changeStatus(session, id, OrderStatus.confirmed, by: staff);
      await orders.changeStatus(
        session,
        id,
        OrderStatus.outForDelivery,
        by: staff,
      );
      final delivered = await orders.changeStatus(
        session,
        id,
        OrderStatus.delivered,
        by: staff,
        code: body['deliveryCode'],
      );
      expect(delivered.pointsEarned, 112);
    });
  });

  // Sin rollback: cada sesión usa su propia conexión, como dos peticiones
  // reales. La base temporal del grupo se borra al terminar.
  withServerpod(
    'Dos pedidos a la vez con el mismo vale',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      test('un vale no sirve dos veces', () async {
        final session = sessionBuilder.build();
        final ledger = RewardLedger(now: () => testNow);
        final orders = _orders(ledger, () => testNow);
        final ana = await completeProfile(
          session,
          await insertUser(session, 'uid-ana'),
        );
        final (rice, _) = await _products(session);
        final item = await insertRewardItem(session);
        final ten = await insertVoucher(
          session,
          ana,
          item,
          code: 'VALE2345',
          expiresAt: testNow.add(const Duration(days: 30)),
        );

        Future<Object?> place() => orders
            .create(
              sessionBuilder.build(),
              customer: ana,
              shopper: const Shopper(emailVerified: true),
              fulfillmentType: FulfillmentType.delivery,
              deliveryAddress: 'Av. Arequipa 123',
              lines: [
                (
                  productId: rice.id!,
                  quantity: 3,
                  shownUnitPriceCents: null,
                  shownLineTotalCents: null,
                ),
              ],
              voucherId: ten.id,
            )
            .then<Object?>(
              (_) => 'ok',
              onError: (Object e) => e is ApiException ? e.message : e,
            );

        final results = await Future.wait([place(), place()]);

        expect(results, unorderedEquals(['ok', 'Este vale ya se usó']));
        expect(await Order.db.count(session), 1);
      });
    },
  );
}
