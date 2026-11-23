import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/delivery_fee_notifier.dart';
import 'package:abarrotes_server/src/orders/delivery_fee_routes.dart';
import 'package:abarrotes_server/src/orders/delivery_fee_service.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/orders/push_delivery_fee_notifier.dart';
import 'package:abarrotes_server/src/rewards/db_voucher_benefits.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_order_events.dart';
import 'package:abarrotes_server/src/rewards/rewards_push.dart';
import 'package:abarrotes_server/src/users/address_book_delivery.dart';
import 'package:abarrotes_server/src/users/address_book_service.dart';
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

/// Guarda los avisos del envío que se le pidieron.
class _RecordingFeeNotifier implements DeliveryFeeNotifier {
  final proposals = <(Order, DeliveryFeeOffer)>[];
  final acceptedCounters = <(Order, DeliveryFeeOffer)>[];

  @override
  void proposed(Order order, DeliveryFeeOffer offer) =>
      proposals.add((order, offer));

  @override
  void counterAccepted(Order order, DeliveryFeeOffer offer) =>
      acceptedCounters.add((order, offer));
}

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('El envío acordado', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late _RecordingFeeNotifier fees;
    late RecordingOrderNotifier statuses;
    late User ana;
    late Product rice;

    setUp(() async {
      session = sessionBuilder.build();
      fees = _RecordingFeeNotifier();
      statuses = RecordingOrderNotifier();
      final ledger = RewardLedger(now: () => testNow);
      final orders = OrdersService(
        pricing: testPromotions(),
        addresses: const AddressBookDelivery(),
        notifier: statuses,
        events: RewardsOrderEvents(
          ledger: ledger,
          vips: const VipService(),
          push: RewardsPush(sender: FakePushSender(), run: (work) async {}),
        ),
        vouchers: DbVoucherBenefits(ledger: ledger),
        now: () => testNow,
      );
      final guards = testGuards(google);
      final server = await serveRoutes(() => session, [
        ...ordersRoutes(orders, guards, shoppers: testShoppers),
        ...deliveryFeeRoutes(
          DeliveryFeeService(
            orders: orders,
            notifier: fees,
            now: () => testNow,
          ),
          guards,
        ),
      ]);
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-staff');
      ana = await completeProfile(
        session,
        await insertUser(session, 'uid-ana'),
      );
      await completeProfile(session, await insertUser(session, 'uid-luis'));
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
      await const AddressBookService().create(
        session,
        ana,
        CustomerAddress(
          userId: ana.id!,
          kind: AddressKind.home,
          line: 'Av. Arequipa 1234, Lince',
          details: 'Dpto 402',
          reference: 'Frente al parque',
          latitude: -12.0853,
          longitude: -77.0346,
        ),
      );
    });

    /// Un pedido de Ana: dos arroces (S/ 49) a su dirección guardada, o
    /// con [body] lo que cambie (recojo, texto, un vale).
    Future<String> place({
      int quantity = 2,
      Map<String, Object?> body = const {},
    }) async {
      final (status, placed) = await client.post('/orders', {
        'items': [
          {'productId': rice.id.toString(), 'quantity': quantity},
        ],
        ...body,
      }, as: 'uid-ana');
      expect(status, 201, reason: '$placed');
      return placed['id'] as String;
    }

    Future<ApiResult> propose(String id, num amount) => client.post(
      '/orders/$id/delivery-fee',
      {'amount': amount},
      as: 'uid-staff',
    );

    Future<ApiResult> respond(
      String id,
      String action,
      Map<String, Object?> body, {
      String as = 'uid-ana',
    }) => client.post('/orders/$id/delivery-fee/$action', body, as: as);

    Future<ApiResult> setStatus(
      String id,
      String status, {
      String? cancelReason,
    }) => client.patch('/orders/$id/status', {
      'status': status,
      'cancelReason': ?cancelReason,
    }, as: 'uid-staff');

    /// La última propuesta del pedido (de la tienda o del cliente).
    Future<String> lastOffer(String id) async =>
        (await DeliveryFeeOffer.db.findFirstRow(
          session,
          where: (o) => o.orderId.equals(UuidValue.withValidation(id)),
          orderByList: (o) => [o.createdAt.desc(), o.id.desc()],
        ))!.id.toString();

    Future<Order> stored(String id) async =>
        (await Order.db.findById(session, UuidValue.withValidation(id)))!;

    Future<int> stock() async =>
        (await Product.db.findById(session, rice.id!))!.currentStock;

    test('proponer pasa a esperar al cliente y avisa por push', () async {
      final id = await place();
      expect((await stored(id)).deliveryFeeStatus, DeliveryFeeStatus.toQuote);

      final (status, body) = await propose(id, 6.2);

      expect(status, 200);
      expect(body['deliveryFeeStatus'], 'waitingCustomer');
      expect(body['deliveryFee'], '6.2');
      // El total todavía no lo suma.
      expect(body['total'], '49');
      expect(body['deliveryFeeOffers'], [
        {
          'id': isA<String>(),
          'fromCustomer': false,
          'amount': '6.2',
          'comment': null,
          'createdAt': isA<String>(),
        },
      ]);
      final (order, offer) = fees.proposals.single;
      expect((order.id.toString(), offer.amountCents), (id, 620));
      expect(
        deliveryFeeProposedMessage(order, offer).body,
        'El envío de tu pedido N.º ${order.number} cuesta S/ 6.20: ábrelo '
        'para responder',
      );
      // El cliente lo ve en Mis pedidos.
      final (_, mine) = await client.get('/orders/mine', as: 'uid-ana');
      final listed = (mine['data'] as List).single as Map;
      expect(listed['deliveryFeeStatus'], 'waitingCustomer');
      expect(listed['counterOffersLeft'], 3);
    });

    test('aceptar suma el envío al total', () async {
      final id = await place();
      await propose(id, 6.2);

      final (status, body) = await respond(id, 'accept', {
        'offerId': await lastOffer(id),
      });

      expect(status, 200);
      expect(body['deliveryFeeStatus'], 'accepted');
      expect((body['deliveryFee'], body['total']), ('6.2', '55.2'));
      final order = await stored(id);
      expect((order.deliveryFeeCents, order.totalCents), (620, 5520));
      // Ya se puede confirmar.
      expect((await setStatus(id, 'confirmed')).$1, 200);
    });

    test('no se confirma sin el envío aceptado', () async {
      final id = await place();

      final (status, body) = await setStatus(id, 'confirmed');
      expect(
        (status, body['message']),
        (
          400,
          'El cliente todavía no aceptó el envío',
        ),
      );
      await propose(id, 6.2);
      expect((await setStatus(id, 'confirmed')).$1, 400);
      await respond(id, 'counter', {
        'offerId': await lastOffer(id),
        'amount': 5,
      });
      expect((await setStatus(id, 'confirmed')).$1, 400);
      expect((await stored(id)).status, OrderStatus.pendingConfirmation);
    });

    test('negociar: tres veces y después no', () async {
      final id = await place();

      for (final (store, mine, left) in [
        (9.0, 6.0, 2),
        (8.5, 7.0, 1),
        (8.0, 7.5, 0),
      ]) {
        await propose(id, store);
        final (status, body) = await respond(id, 'counter', {
          'offerId': await lastOffer(id),
          'amount': mine,
        });
        expect(status, 200);
        expect(body['deliveryFeeStatus'], 'customerCountered');
        expect(body['counterOffersLeft'], left);
      }
      await propose(id, 7.8);
      final (status, body) = await respond(id, 'counter', {
        'offerId': await lastOffer(id),
        'amount': 7,
      });
      expect(
        (status, body['message']),
        (
          409,
          'Ya usaste tus 3 propuestas: acepta, cancela o recoge en tienda',
        ),
      );
      // Aceptar sí.
      final (accepted, _) = await respond(id, 'accept', {
        'offerId': await lastOffer(id),
      });
      expect(accepted, 200);
      expect(
        await DeliveryFeeOffer.db.count(
          session,
          where: (o) => o.orderId.equals(UuidValue.withValidation(id)),
        ),
        7,
      );
    });

    test('la contrapropuesta tiene que ser menor', () async {
      final id = await place();
      await propose(id, 6.2);
      final offerId = await lastOffer(id);

      for (final amount in [6.2, 7]) {
        final (status, body) = await respond(id, 'counter', {
          'offerId': offerId,
          'amount': amount,
        });
        expect(
          (status, body['message']),
          (
            400,
            'Propón un monto menor a S/ 6.20',
          ),
        );
      }
      final (long, _) = await respond(id, 'counter', {
        'offerId': offerId,
        'amount': 5,
        'comment': 'x' * 141,
      });
      expect(long, 400);
      expect(
        (await stored(id)).deliveryFeeStatus,
        DeliveryFeeStatus.waitingCustomer,
      );
    });

    test('la tienda acepta la contrapropuesta y avisa', () async {
      final id = await place();
      await propose(id, 6.2);
      final (_, countered) = await respond(id, 'counter', {
        'offerId': await lastOffer(id),
        'amount': 5,
        'comment': 'Es cerca, a 5 cuadras',
      });
      expect(
        (countered['deliveryFeeOffers'] as List).last,
        containsPair('comment', 'Es cerca, a 5 cuadras'),
      );

      final (status, body) = await client.post(
        '/orders/$id/delivery-fee/accept-counter',
        {'offerId': await lastOffer(id)},
        as: 'uid-staff',
      );

      expect(status, 200);
      expect(body['deliveryFeeStatus'], 'accepted');
      expect((body['deliveryFee'], body['total']), ('5', '54'));
      final (order, offer) = fees.acceptedCounters.single;
      expect(
        deliveryFeeCounterAcceptedMessage(order, offer).body,
        'La tienda aceptó tu propuesta: el envío queda en S/ 5.00',
      );
    });

    test('una nueva propuesta reemplaza a la anterior: responder la vieja es '
        '409', () async {
      final id = await place();
      await propose(id, 9);
      final old = await lastOffer(id);
      await propose(id, 6.2);

      final (status, body) = await respond(id, 'accept', {'offerId': old});
      expect(
        (status, body['message']),
        (
          409,
          'La tienda cambió el costo: revísalo',
        ),
      );
      expect((await stored(id)).deliveryFeeCents, 620);

      // Ya respondida (con una contrapropuesta), tampoco.
      final current = await lastOffer(id);
      await respond(id, 'counter', {'offerId': current, 'amount': 5});
      final (again, againBody) = await respond(id, 'accept', {
        'offerId': current,
      });
      expect(
        (again, againBody['message']),
        (
          409,
          'Ya respondiste esta propuesta',
        ),
      );
    });

    test('cancelar por rechazo devuelve el stock y el vale', () async {
      final tenOff = await insertRewardItem(session, minPurchaseCents: 5000);
      final ten = await insertVoucher(
        session,
        ana,
        tenOff,
        code: 'VALE2345',
        expiresAt: testNow.add(const Duration(days: 30)),
      );
      final id = await place(
        quantity: 3,
        body: {'voucherId': ten.id.toString()},
      );
      expect(await stock(), 47);
      await propose(id, 6.2);

      final (status, body) = await respond(id, 'reject', {
        'offerId': await lastOffer(id),
        'then': 'cancel',
      });

      expect(status, 200);
      expect(body['status'], 'cancelled');
      expect(body['cancelReason'], 'No aceptaste el envío');
      expect(await stock(), 50);
      final back = (await RewardVoucher.db.findById(session, ten.id!))!;
      expect(back.status, RewardVoucherStatus.available);
      // Avisa como cualquier cancelación.
      expect(statuses.changed.single.status, OrderStatus.cancelled);
    });

    test('recoger genera el código de recojo y quita el envío', () async {
      final tenOff = await insertRewardItem(session, minPurchaseCents: 5000);
      final ten = await insertVoucher(
        session,
        ana,
        tenOff,
        code: 'VALE2345',
        expiresAt: testNow.add(const Duration(days: 30)),
      );
      final id = await place(
        quantity: 3,
        body: {'voucherId': ten.id.toString()},
      );
      await propose(id, 6.2);
      // Esperando a la tienda (con su contrapropuesta), también puede.
      await respond(id, 'counter', {
        'offerId': await lastOffer(id),
        'amount': 5,
      });

      final (status, body) = await respond(id, 'reject', {
        'offerId': await lastOffer(id),
        'then': 'pickup',
      });

      expect(status, 200);
      expect(body['fulfillmentType'], 'pickup');
      expect(body['deliveryFeeStatus'], 'notNeeded');
      expect(body['status'], 'pendingConfirmation');
      final order = await stored(id);
      expect(order.pickupCode, hasLength(6));
      expect(order.deliveryCode, isNull);
      expect(
        (
          order.deliveryAddress,
          order.deliveryAddressLabel,
          order.deliveryLatitude,
        ),
        (null, null, null),
      );
      // Sin envío y con el vale: S/ 73.50 − S/ 10.
      expect((order.deliveryFeeCents, order.totalCents), (0, 6350));
      final used = (await RewardVoucher.db.findById(session, ten.id!))!;
      expect(used.status, RewardVoucherStatus.used);
      // Sigue el camino del recojo.
      expect((await setStatus(id, 'confirmed')).$1, 200);
    });

    test('responder un pedido que la tienda ya canceló es 409', () async {
      final id = await place();
      await propose(id, 6.2);
      final offerId = await lastOffer(id);
      await setStatus(id, 'cancelled', cancelReason: 'El cliente no respondió');

      for (final (action, body) in [
        ('accept', {'offerId': offerId}),
        ('counter', {'offerId': offerId, 'amount': 5}),
        ('reject', {'offerId': offerId, 'then': 'pickup'}),
      ]) {
        final (status, error) = await respond(id, action, body);
        expect(
          (status, error['message']),
          (
            409,
            'El pedido ya no espera tu respuesta',
          ),
          reason: action,
        );
      }
      final order = await stored(id);
      expect(order.status, OrderStatus.cancelled);
      expect(order.fulfillmentType, FulfillmentType.delivery);
      expect(order.totalCents, 4900);
    });

    test('un envío aceptado no se cambia', () async {
      final id = await place();
      await propose(id, 6.2);
      await respond(id, 'accept', {'offerId': await lastOffer(id)});

      final (status, body) = await propose(id, 3);
      expect((status, body['message']), (409, 'El envío ya está aceptado'));
      final (counter, _) = await client.post(
        '/orders/$id/delivery-fee/accept-counter',
        {'offerId': await lastOffer(id)},
        as: 'uid-staff',
      );
      expect(counter, 409);
      expect((await stored(id)).totalCents, 5520);
    });

    test('los pedidos de recojo y de texto se confirman como hoy', () async {
      final pickup = await place(body: {'fulfillmentType': 'pickup'});
      final text = await place(
        body: {
          'fulfillmentType': 'delivery',
          'deliveryAddress': 'Jr. Lima 5, Barranco',
        },
      );

      for (final id in [pickup, text]) {
        expect(
          (await stored(id)).deliveryFeeStatus,
          DeliveryFeeStatus.notNeeded,
        );
        final (status, body) = await propose(id, 6.2);
        expect(
          (status, body['message']),
          (
            409,
            'Este pedido no lleva envío',
          ),
        );
        expect((await setStatus(id, 'confirmed')).$1, 200);
      }
    });

    test('solo el dueño responde; solo el personal propone', () async {
      final id = await place();
      await propose(id, 6.2);
      final offerId = await lastOffer(id);

      final (other, body) = await respond(id, 'accept', {
        'offerId': offerId,
      }, as: 'uid-luis');
      expect((other, body['message']), (404, 'Pedido no encontrado'));
      expect(
        (await client.post(
          '/orders/$id/delivery-fee',
          {'amount': 1},
          as: 'uid-ana',
        )).$1,
        403,
      );
      expect(
        (await client.post('/orders/$id/delivery-fee/accept', {
          'offerId': offerId,
        })).$1,
        401,
      );
      // La tienda no responde por el cliente.
      expect(
        (await respond(id, 'accept', {
          'offerId': offerId,
        }, as: 'uid-staff')).$1,
        404,
      );
      final (range, _) = await propose(id, 200.01);
      expect(range, 400);
    });

    test('cancelar con motivo', () async {
      final id = await place();

      final (short, _) = await setStatus(id, 'cancelled', cancelReason: 'no');
      expect(short, 400);
      final (wrong, wrongBody) = await setStatus(
        id,
        'confirmed',
        cancelReason: 'El cliente no respondió',
      );
      expect(wrong, 400);
      expect(wrongBody['message'], ['cancelReason va solo al cancelar']);

      final (status, body) = await setStatus(
        id,
        'cancelled',
        cancelReason: 'El cliente no respondió',
      );
      expect(status, 200);
      expect(body['cancelReason'], 'El cliente no respondió');
      final (_, mine) = await client.get('/orders/mine', as: 'uid-ana');
      expect(
        ((mine['data'] as List).single as Map)['cancelReason'],
        'El cliente no respondió',
      );
      // Sin motivo, como siempre.
      final other = await place();
      final (plain, plainBody) = await setStatus(other, 'cancelled');
      expect((plain, plainBody['cancelReason']), (200, null));
    });

    test('el panel ve la distancia', () async {
      final id = await place();

      final (_, body) = await propose(id, 6.2);

      // Sin la tarifa de la tienda, no hay estimado ni distancia.
      expect(body['deliveryFeeEstimate'], isNull);
      expect(body['deliveryDistanceKm'], isNull);
      expect(body['customer'], isNotNull);
    });
  });
}
