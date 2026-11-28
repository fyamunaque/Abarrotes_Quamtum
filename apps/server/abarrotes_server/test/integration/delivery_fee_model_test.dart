import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/http_harness.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('El modelo del envío acordado', (sessionBuilder, _) {
    late Session session;

    setUp(() => session = sessionBuilder.build());

    Future<Order> insertOrder(User customer) => Order.db.insertRow(
      session,
      Order(
        customerId: customer.id!,
        totalCents: 3380,
        deliveryAddress: 'Av. Arequipa 1234, Lince',
      ),
    );

    test('un pedido nuevo no necesita envío', () async {
      final ana = await insertUser(session, 'uid-ana');
      final order = await insertOrder(ana);

      final read = (await Order.db.findById(session, order.id!))!;
      expect(read.deliveryFeeStatus, DeliveryFeeStatus.notNeeded);
      expect(read.deliveryFeeCents, 0);
      expect(read.deliveryFeeEstimateCents, isNull);
      expect(read.deliveryDistanceMeters, isNull);
      expect(read.cancelReason, isNull);
    });

    test('el estado del envío se guarda por nombre', () async {
      final ana = await insertUser(session, 'uid-ana');
      final order = await insertOrder(ana);

      await Order.db.updateRow(
        session,
        order.copyWith(
          deliveryFeeStatus: DeliveryFeeStatus.waitingCustomer,
          deliveryFeeCents: 690,
          deliveryFeeEstimateCents: 650,
          deliveryDistanceMeters: 3120,
        ),
      );

      final read = (await Order.db.findById(session, order.id!))!;
      expect(read.deliveryFeeStatus, DeliveryFeeStatus.waitingCustomer);
      expect(
        (read.deliveryFeeCents, read.deliveryFeeEstimateCents),
        (690, 650),
      );
      expect(read.deliveryDistanceMeters, 3120);
      expect(
        DeliveryFeeStatus.waitingCustomer.toJson(),
        'waitingCustomer',
      );
    });

    test('las propuestas se guardan en orden', () async {
      final ana = await insertUser(session, 'uid-ana');
      final cajera = await insertUser(session, 'uid-cajera');
      final order = await insertOrder(ana);
      final start = DateTime.utc(2026, 11, 18, 15);

      final made = [
        DeliveryFeeOffer(
          orderId: order.id!,
          fromCustomer: false,
          amountCents: 900,
          staffUserId: cajera.id,
          createdAt: start,
        ),
        DeliveryFeeOffer(
          orderId: order.id!,
          fromCustomer: true,
          amountCents: 600,
          comment: 'Es cerca, a 5 cuadras',
          createdAt: start.add(const Duration(minutes: 3)),
        ),
        DeliveryFeeOffer(
          orderId: order.id!,
          fromCustomer: false,
          amountCents: 750,
          staffUserId: cajera.id,
          createdAt: start.add(const Duration(minutes: 5)),
        ),
      ];
      // Desordenadas a propósito: el orden lo da createdAt.
      for (final i in [0, 2, 1]) {
        await DeliveryFeeOffer.db.insertRow(session, made[i]);
      }

      final offers = await DeliveryFeeOffer.db.find(
        session,
        where: (o) => o.orderId.equals(order.id),
        orderBy: (o) => o.createdAt,
      );
      expect(
        [for (final o in offers) (o.fromCustomer, o.amountCents, o.comment)],
        [
          (false, 900, null),
          (true, 600, 'Es cerca, a 5 cuadras'),
          (false, 750, null),
        ],
      );
      expect(offers.first.staffUserId, cajera.id);
      expect(offers[1].staffUserId, isNull);
    });

    test('la tienda arranca sin tarifa, con el ajuste por calles en 130', () {
      final settings = StoreSettings(name: 'Tienda', address: 'Av. 1');

      expect(
        (settings.deliveryBaseCents, settings.deliveryPerKmCents),
        (0, 0),
      );
      expect(settings.deliveryRoadFactorPercent, 130);
      expect(settings.deliveryZoneMeters, isNull);
      expect(settings.freeDeliveryFromCents, isNull);
    });
  });
}
