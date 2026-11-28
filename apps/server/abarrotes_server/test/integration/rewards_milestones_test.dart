// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:abarrotes_server/src/auth/firebase_auth_middleware.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_account_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_order_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_push.dart';
import 'package:abarrotes_server/src/users/users_routes.dart';
import 'package:abarrotes_server/src/users/users_service.dart';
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

  withServerpod('Hitos de la cuenta y referidos', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late Category groceries;
    late Product rice;

    setUp(() async {
      session = sessionBuilder.build();
      final ledger = RewardLedger(now: () => testNow);
      final guards = testGuards(google);
      final server = await serveRoutes(
        () => session,
        [
          ...usersRoutes(
            UsersService(events: RewardsAccountEvents(ledger: ledger)),
            guards,
            shoppers: testShoppers,
          ),
          ...ordersRoutes(
            OrdersService(
              pricing: testPromotions(),
              events: RewardsOrderEvents(
                ledger: ledger,
                vips: const VipService(),
                push: RewardsPush(sender: FakePushSender(), run: (_) async {}),
              ),
              now: () => testNow,
            ),
            guards,
            shoppers: testShoppers,
          ),
        ],
        middleware: {'/users': firebaseAuthMiddleware(guards.verifier)},
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-staff');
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
      await RewardSettings.db.insertRow(
        session,
        RewardSettings(enabled: true, inactivityMonths: 12),
      );
    });

    Future<RewardRule> milestone(
      RewardMilestone which,
      int points, {
      bool active = true,
    }) => RewardRule.db.insertRow(
      session,
      RewardRule(
        name: 'Hito ${which.name}',
        type: RewardRuleType.milestone,
        milestone: which,
        points: points,
        active: active,
      ),
    );

    Future<RewardRule> referral() => RewardRule.db.insertRow(
      session,
      RewardRule(
        name: 'Referidos',
        type: RewardRuleType.referral,
        inviterPoints: 100,
        inviteePoints: 60,
      ),
    );

    Future<int> balanceOf(User user) async =>
        (await RewardAccount.db.findFirstRow(
          session,
          where: (account) => account.userId.equals(user.id),
        ))?.balance ??
        0;

    /// Los motivos de los movimientos sin pedido (hitos y referidos).
    Future<List<String?>> reasons() async => [
      for (final entry in await RewardPointEntry.db.find(
        session,
        where: (entry) => entry.orderId.equals(null),
      ))
        entry.reason,
    ];

    Future<User> userOf(String uid) async => (await User.db.findFirstRow(
      session,
      where: (user) => user.firebaseUid.equals(uid),
    ))!;

    /// Un pedido de [customer] en camino, sin código: se entrega con PATCH.
    Future<Order> onTheWay(User customer) async {
      final order = await Order.db.insertRow(
        session,
        Order(
          status: OrderStatus.outForDelivery,
          totalCents: 4900,
          subtotalCents: 4900,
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
          quantity: 2,
          unitPriceCents: 2450,
          listUnitPriceCents: 2450,
          lineTotalCents: 4900,
        ),
      );
      return order;
    }

    Future<void> deliver(Order order) async {
      final (status, _) = await client.patch(
        '/orders/${order.id}/status',
        {'status': 'delivered'},
        as: 'uid-staff',
      );
      expect(status, 200);
    }

    test('crear la cuenta da el hito de registro una sola vez', () async {
      await milestone(RewardMilestone.signup, 30);

      await client.get('/users/me', as: 'uid-ana');
      await client.get('/users/me', as: 'uid-ana');

      expect(await balanceOf(await userOf('uid-ana')), 30);
      expect(await reasons(), ['Por crear tu cuenta']);
    });

    test('completar celular y DNI da el hito', () async {
      await milestone(RewardMilestone.profileComplete, 40);
      await client.get('/users/me', as: 'uid-ana');

      await client.patch('/users/me', {'phone': '987654321'}, as: 'uid-ana');
      final ana = await userOf('uid-ana');
      expect(await balanceOf(ana), 0, reason: 'falta el DNI');

      await client.patch('/users/me', {'dni': '12345678'}, as: 'uid-ana');
      expect(await balanceOf(ana), 40);

      // Volver a guardar no lo repite.
      await client.patch('/users/me', {'phone': '912345678'}, as: 'uid-ana');
      expect(await balanceOf(ana), 40);
    });

    test('el primer pedido entregado da su hito; el segundo no', () async {
      await milestone(RewardMilestone.firstOrder, 50);
      final ana = await insertUser(session, 'uid-ana');

      await deliver(await onTheWay(ana));
      await deliver(await onTheWay(ana));

      expect(await balanceOf(ana), 50);
      expect(await reasons(), ['Por tu primer pedido']);
    });

    test(
      'el referido da puntos a los dos al entregarse el primer pedido del '
      'invitado',
      () async {
        await referral();
        final beto = await insertUser(session, 'uid-beto');
        final ana = await insertUser(session, 'uid-ana');
        await RewardAccount.db.insertRow(
          session,
          RewardAccount(
            userId: beto.id!,
            lastActivityAt: testNow,
            referralCode: 'BETO2345',
          ),
        );
        await RewardAccount.db.insertRow(
          session,
          RewardAccount(
            userId: ana.id!,
            lastActivityAt: testNow,
            referralCode: 'ANA23456',
            referredByUserId: beto.id,
          ),
        );

        await deliver(await onTheWay(ana));
        await deliver(await onTheWay(ana));

        expect(await balanceOf(beto), 100);
        expect(await balanceOf(ana), 60);
        // Para el historial: de dónde vino cada uno.
        expect(
          await reasons(),
          unorderedEquals([
            'Por invitar a un amigo',
            'Por aceptar una invitación',
          ]),
        );
      },
    );

    test('un hito con la regla apagada no da nada', () async {
      await milestone(RewardMilestone.signup, 30, active: false);

      await client.get('/users/me', as: 'uid-ana');

      expect(await balanceOf(await userOf('uid-ana')), 0);
    });
  });
}
