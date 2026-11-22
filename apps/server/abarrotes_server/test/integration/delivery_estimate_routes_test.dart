import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_order_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_push.dart';
import 'package:abarrotes_server/src/store/store_delivery_rates.dart';
import 'package:abarrotes_server/src/users/address_book_delivery.dart';
import 'package:abarrotes_server/src/users/address_book_service.dart';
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

  withServerpod('El estimado del envío', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late User ana;
    late Product rice;
    const book = AddressBookService();

    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        ordersRoutes(
          OrdersService(
            pricing: testPromotions(),
            addresses: const AddressBookDelivery(),
            rates: const StoreDeliveryRates(),
            events: RewardsOrderEvents(
              ledger: RewardLedger(now: () => testNow),
              vips: const VipService(),
              push: RewardsPush(sender: FakePushSender(), run: (work) async {}),
            ),
            now: () => testNow,
          ),
          testGuards(google),
          shoppers: testShoppers,
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-staff');
      ana = await completeProfile(
        session,
        await insertUser(session, 'uid-ana'),
      );
      final groceries = await Category.db.insertRow(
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
      // La tienda en Lince: S/ 3.00 de base y S/ 1.00 por km.
      await StoreSettings.db.insertRow(
        session,
        StoreSettings(
          name: "Neil's Food Services",
          address: 'Av. Arequipa 1234, Lince',
          latitude: -12.087,
          longitude: -77.039,
          deliveryBaseCents: 300,
          deliveryPerKmCents: 100,
        ),
      );
    });

    /// A 2 345 m de la tienda en línea recta (3 049 m con el 130 %): la
    /// primera, la principal.
    Future<CustomerAddress> far() => book.create(
      session,
      ana,
      CustomerAddress(
        userId: ana.id!,
        kind: AddressKind.home,
        line: 'Av. Brasil 2100, Pueblo Libre',
        latitude: -12.065910908341205,
        longitude: -77.039,
      ),
    );

    /// Sin la ubicación del GPS.
    Future<CustomerAddress> noLocation() => book.create(
      session,
      ana,
      CustomerAddress(
        userId: ana.id!,
        kind: AddressKind.work,
        line: 'Av. Javier Prado Este 2465, San Borja',
      ),
    );

    List<Map<String, Object>> twoRice() => [
      {'productId': rice.id.toString(), 'quantity': 2},
    ];

    Future<Order> stored(Object? id) async => (await Order.db.findById(
      session,
      UuidValue.withValidation(id! as String),
    ))!;

    test('la cotización trae el estimado de la dirección', () async {
      await far();
      final office = await noLocation();

      // Sin addressId, la principal: 610 céntimos a 3.0 km.
      final (status, body) = await client.post('/orders/quote', {
        'items': twoRice(),
      }, as: 'uid-ana');
      expect(status, 200);
      expect(body['delivery'], {
        'estimate': '6.1',
        'distanceKm': 3.0,
        'outsideZone': false,
      });
      // El total de los productos no suma el envío.
      expect(body['total'], '49');

      // Una sin ubicación: no se sabe.
      const unknown = {
        'estimate': null,
        'distanceKm': null,
        'outsideZone': false,
      };
      final (_, other) = await client.post('/orders/quote', {
        'items': twoRice(),
        'addressId': office.id.toString(),
      }, as: 'uid-ana');
      expect(other['delivery'], unknown);

      // Sin cuenta, o con una dirección que no es suya, tampoco.
      final (_, anonymous) = await client.post('/orders/quote', {
        'items': twoRice(),
      });
      expect(anonymous['delivery'], unknown);
      final (foreignStatus, foreign) = await client.post('/orders/quote', {
        'items': twoRice(),
        'addressId': '01890a5d-ac96-774b-bcce-b302099a8057',
      }, as: 'uid-ana');
      expect(foreignStatus, 200);
      expect(foreign['delivery'], unknown);
    });

    test('desde el monto de envío gratis, el estimado es 0', () async {
      await far();
      final settings = (await StoreSettings.db.find(session)).single;
      await StoreSettings.db.updateRow(
        session,
        settings.copyWith(
          freeDeliveryFromCents: 4900,
          deliveryZoneMeters: 3000,
        ),
      );

      final (_, body) = await client.post('/orders/quote', {
        'items': twoRice(),
      }, as: 'uid-ana');

      expect(body['delivery'], {
        'estimate': '0',
        'distanceKm': 3.0,
        'outsideZone': true,
      });
    });

    test('el pedido queda por calcular con su estimado', () async {
      await far();

      final (status, body) = await client.post('/orders', {
        'fulfillmentType': 'delivery',
        'items': twoRice(),
      }, as: 'uid-ana');

      expect(status, 201);
      final order = await stored(body['id']);
      expect(order.deliveryFeeStatus, DeliveryFeeStatus.toQuote);
      expect(order.deliveryFeeEstimateCents, 610);
      expect(order.deliveryDistanceMeters, 3049);
      // Todavía no suma envío.
      expect((order.deliveryFeeCents, order.totalCents), (0, 4900));

      // Sin ubicación, por calcular igual, sin estimado.
      final office = await noLocation();
      final (_, other) = await client.post('/orders', {
        'addressId': office.id.toString(),
        'items': twoRice(),
      }, as: 'uid-ana');
      final unknown = await stored(other['id']);
      expect(unknown.deliveryFeeStatus, DeliveryFeeStatus.toQuote);
      expect(
        (unknown.deliveryFeeEstimateCents, unknown.deliveryDistanceMeters),
        (null, null),
      );
    });

    test('con recojo o texto, sin envío', () async {
      await far();

      final (_, pickup) = await client.post('/orders', {
        'fulfillmentType': 'pickup',
        'items': twoRice(),
      }, as: 'uid-ana');
      final (_, text) = await client.post('/orders', {
        'fulfillmentType': 'delivery',
        'deliveryAddress': 'Jr. Lima 5, Barranco',
        'items': twoRice(),
      }, as: 'uid-ana');

      for (final id in [pickup['id'], text['id']]) {
        final order = await stored(id);
        expect(order.deliveryFeeStatus, DeliveryFeeStatus.notNeeded);
        expect(order.deliveryFeeEstimateCents, isNull);
        expect(order.deliveryDistanceMeters, isNull);
      }
    });

    test('los puntos no cuentan el envío', () async {
      await RewardSettings.db.insertRow(
        session,
        RewardSettings(enabled: true, inactivityMonths: 12),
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
      // S/ 195 de productos y S/ 10 de envío aceptado: S/ 205 en total.
      final order = await Order.db.insertRow(
        session,
        Order(
          number: 1024,
          status: OrderStatus.outForDelivery,
          totalCents: 20500,
          subtotalCents: 19500,
          deliveryAddress: 'Av. Brasil 2100, Pueblo Libre',
          deliveryFeeStatus: DeliveryFeeStatus.accepted,
          deliveryFeeCents: 1000,
          customerId: ana.id!,
          createdAt: testNow,
          updatedAt: testNow,
        ),
      );
      await OrderItem.db.insertRow(
        session,
        OrderItem(
          orderId: order.id!,
          productId: rice.id!,
          quantity: 1,
          unitPriceCents: 19500,
          listUnitPriceCents: 19500,
          lineTotalCents: 19500,
        ),
      );

      final (status, body) = await client.patch(
        '/orders/${order.id}/status',
        {'status': 'delivered'},
        as: 'uid-staff',
      );

      // Con el envío serían 20; sin él, 10.
      expect(status, 200);
      expect(body['pointsEarned'], 10);
    });
  });
}
