// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/orders/order_events.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_order_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_push.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/fake_push.dart';
import '../support/http_harness.dart';
import '../support/promotions_setup.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Los pedidos dan puntos', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late RewardLedger ledger;
    late FakePushSender push;
    late RewardsOrderEvents events;
    late User customer;
    late User staff;
    late Category groceries;
    late Product rice;

    setUp(() async {
      session = sessionBuilder.build();
      ledger = RewardLedger(now: () => testNow);
      push = FakePushSender();
      events = RewardsOrderEvents(
        ledger: ledger,
        vips: const VipService(),
        push: RewardsPush(sender: push, run: (work) async {}),
      );
      final server = await serveRoutes(
        () => session,
        ordersRoutes(
          OrdersService(
            pricing: testPromotions(),
            events: events,
            now: () => testNow,
          ),
          testGuards(google),
          shoppers: testShoppers,
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      staff = await insertStaff(session, 'uid-staff');
      customer = await insertUser(session, 'uid-cliente');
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
          currentStock: 50,
        ),
      );
    });

    Future<void> configure({bool enabled = true, int vipPercent = 100}) async {
      await RewardSettings.db.insertRow(
        session,
        RewardSettings(
          enabled: enabled,
          inactivityMonths: 12,
          vipMultiplierPercent: vipPercent,
        ),
      );
      await RewardRule.db.insertRow(
        session,
        RewardRule(
          name: '10 puntos por cada S/ 100',
          type: RewardRuleType.purchase,
          pointsPerStep: 10,
          stepCents: 10000,
        ),
      );
    }

    /// Un pedido de 10 arroces (S/ 245) en camino, sin código de entrega
    /// (como los de antes): se entrega con un PATCH.
    Future<Order> onTheWay() async {
      final order = await Order.db.insertRow(
        session,
        Order(
          number: 1024,
          status: OrderStatus.outForDelivery,
          totalCents: 24500,
          subtotalCents: 24500,
          deliveryAddress: 'Av. Arequipa 123',
          customerId: customer.id!,
          createdAt: testNow,
          updatedAt: testNow,
        ),
      );
      await OrderItem.db.insertRow(
        session,
        OrderItem(
          orderId: order.id!,
          productId: rice.id!,
          quantity: 10,
          unitPriceCents: 2450,
          listUnitPriceCents: 2450,
          lineTotalCents: 24500,
        ),
      );
      return order;
    }

    Future<ApiResult> setStatus(Order order, OrderStatus status) =>
        client.patch(
          '/orders/${order.id}/status',
          {'status': status.name},
          as: 'uid-staff',
        );

    Future<int> balance() async =>
        (await RewardAccount.db.findFirstRow(
          session,
          where: (account) => account.userId.equals(customer.id),
        ))?.balance ??
        0;

    test('al entregarse, acredita los puntos y el pedido los guarda', () async {
      await configure();
      final order = await onTheWay();

      final (status, body) = await setStatus(order, OrderStatus.delivered);

      expect(status, 200);
      expect(body['pointsEarned'], 20);
      expect(
        (await Order.db.findById(session, order.id!))!.pointsEarned,
        20,
      );
      expect(await balance(), 20);
      final (_, mine) = await client.get('/orders/mine', as: 'uid-cliente');
      expect((mine['data'] as List).single['pointsEarned'], 20);
    });

    test('el mismo pedido no acredita dos veces', () async {
      await configure();
      final order = await onTheWay();
      final lines = <PointsLine>[
        (
          productId: rice.id!,
          categoryId: groceries.id!,
          quantity: 10,
          lineTotalCents: 24500,
          isGift: false,
        ),
      ];

      Future<int> deliver() => session.db.transaction(
        (transaction) => events.delivered(session, order, lines, transaction),
      );

      expect(await deliver(), 20);
      expect(await deliver(), 0);
      expect(await balance(), 20);
      expect(
        await RewardPointEntry.db.count(
          session,
          where: (entry) => entry.kind.equals(RewardEntryKind.earned),
        ),
        1,
      );
    });

    test('un pedido cancelado no da puntos', () async {
      await configure();
      final order = await onTheWay();

      final (status, body) = await setStatus(order, OrderStatus.cancelled);

      expect(status, 200);
      expect(body['pointsEarned'], isNull);
      expect(await RewardPointEntry.db.count(session), 0);
    });

    test('con el módulo apagado no acredita nada', () async {
      await configure(enabled: false);
      final order = await onTheWay();

      final (_, body) = await setStatus(order, OrderStatus.delivered);

      expect(body['pointsEarned'], 0);
      expect(await RewardPointEntry.db.count(session), 0);
    });

    test('un VIP activo gana con su multiplicador', () async {
      await configure(vipPercent: 150);
      await VipCustomer.db.insertRow(
        session,
        VipCustomer(email: customer.email, addedByUserId: staff.id!),
      );
      final order = await onTheWay();

      final (_, body) = await setStatus(order, OrderStatus.delivered);

      expect(body['pointsEarned'], 30);
    });

    test('la cotización estima los puntos', () async {
      await configure();
      final items = [
        {'productId': rice.id.toString(), 'quantity': 10},
      ];

      final (_, withAccount) = await client.post('/orders/quote', {
        'items': items,
      }, as: 'uid-cliente');
      final (_, anonymous) = await client.post('/orders/quote', {
        'items': items,
      });

      expect(withAccount['pointsEstimate'], 20);
      expect(anonymous['pointsEstimate'], 0);
    });

    test('el aviso dice cuántos puntos ganó', () async {
      await configure();
      await DeviceToken.db.insertRow(
        session,
        DeviceToken(token: 'tel-ana', userId: customer.id!),
      );
      final order = (await onTheWay()).copyWith(
        status: OrderStatus.delivered,
        pointsEarned: 20,
      );

      await RewardsPush(
        sender: push,
        run: (work) async {},
      ).notifyNow(session, order);

      final (token, message) = push.sent.single;
      expect(token, 'tel-ana');
      expect(message.body, 'Ganaste 20 puntos con tu pedido N.º 1024.');
      expect(message.data['type'], 'reward_points');
    });
  });
}
