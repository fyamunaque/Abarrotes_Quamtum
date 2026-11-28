import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/orders/fulfillment.dart';
import 'package:neils/orders/http_order_repository.dart';
import 'package:neils/orders/order.dart';
import 'package:neils/orders/order_filter.dart';
import 'package:neils/orders/order_repository.dart';
import 'package:neils/orders/order_status.dart';

void main() {
  http.Response json(int status, Object? body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );

  HttpOrderRepository repository(MockClientHandler handler) =>
      HttpOrderRepository(
        ApiClient(MockClient(handler), baseUrl: Uri.parse('http://api.pe')),
      );

  /// Un pedido como lo manda el servidor (orderJson en apps/server).
  const order = {
    'id': 'o-1',
    'status': 'outForDelivery',
    'total': '12.3',
    'deliveryAddress': 'Av. Arequipa 123',
    'deliveryAddressLabel': 'Casa',
    'deliveryDetails': 'Dpto 402',
    'deliveryReference': 'Frente al parque',
    'createdAt': '2026-10-04T15:30:00.000Z',
    'updatedAt': '2026-10-04T16:00:00.000Z',
    'customerId': 'u-1',
    'items': [
      {
        'id': 'i-1',
        'quantity': 2,
        'unitPrice': '3.9',
        'orderId': 'o-1',
        'productId': 'p-arroz',
        'product': {'id': 'p-arroz', 'name': 'Arroz', 'imageUrl': null},
      },
      {
        'id': 'i-2',
        'quantity': 1,
        'unitPrice': '4.5',
        'orderId': 'o-1',
        'productId': 'p-aceite',
        'product': {'id': 'p-aceite', 'name': 'Aceite', 'imageUrl': null},
      },
    ],
  };

  void expectOrder(Order order) {
    expect(order.id, 'o-1');
    expect(order.status, OrderStatus.outForDelivery);
    expect(order.totalCents, 1230);
    expect(order.deliveryAddress, 'Av. Arequipa 123');
    expect(order.deliveryAddressLabel, 'Casa');
    expect(order.deliveryDetails, 'Dpto 402');
    expect(order.deliveryReference, 'Frente al parque');
    expect(order.deliverySummary, 'Casa · Av. Arequipa 123, Dpto 402');
    // La ubicación solo la manda el panel.
    expect(order.deliveryLocation, isNull);
    expect(order.createdAt, DateTime.utc(2026, 10, 4, 15, 30));
    expect(
      [
        for (final line in order.lines)
          (line.productId, line.name, line.quantity, line.unitPriceCents),
      ],
      [('p-arroz', 'Arroz', 2, 390), ('p-aceite', 'Aceite', 1, 450)],
    );
    expect(order.lines.first.lineTotalCents, 780);
  }

  test('hacer un pedido: POST /orders con el token y el precio del carrito, '
      'que el servidor solo compara', () async {
    late http.Request sent;
    final placed =
        await repository((request) async {
          sent = request;
          return json(201, order);
        }).place(
          'el-token',
          addressId: 'a-casa',
          lines: [
            (
              productId: 'p-arroz',
              quantity: 2,
              shownUnitPriceCents: 350,
              shownLineTotalCents: 600,
            ),
            (
              productId: 'p-aceite',
              quantity: 1,
              shownUnitPriceCents: null,
              shownLineTotalCents: null,
            ),
          ],
        );

    expect(sent.method, 'POST');
    expect(sent.url.path, '/orders');
    expect(sent.headers['authorization'], 'Bearer el-token');
    expect(jsonDecode(sent.body), {
      'fulfillmentType': 'delivery',
      // La dirección guardada, no el texto.
      'addressId': 'a-casa',
      'items': [
        {
          'productId': 'p-arroz',
          'quantity': 2,
          'unitPrice': 3.5,
          // El total de la línea que mostraba la cotización.
          'lineTotal': 6.0,
        },
        {'productId': 'p-aceite', 'quantity': 1},
      ],
    });
    expectOrder(placed);
    expect(placed.priceChanges, isEmpty);
  });

  test('la ubicación de la entrega, como la manda el panel', () {
    final withLocation = Order.fromJson({
      ...order,
      'deliveryLocation': {'latitude': -12.0853, 'longitude': -77},
    });

    expect(withLocation.deliveryLocation, (
      latitude: -12.0853,
      longitude: -77.0,
    ));
  });

  test('para recoger en tienda: sin dirección', () async {
    late http.Request sent;
    await repository((request) async {
      sent = request;
      return json(201, {
        ...order,
        'fulfillmentType': 'pickup',
        'deliveryAddress': null,
        'pickupCode': 'K7M2XQ',
      });
    }).place(
      't',
      fulfillmentType: FulfillmentType.pickup,
      addressId: 'no se manda',
      lines: [
        (
          productId: 'p-arroz',
          quantity: 1,
          shownUnitPriceCents: null,
          shownLineTotalCents: null,
        ),
      ],
    );

    expect(jsonDecode(sent.body), {
      'fulfillmentType': 'pickup',
      'items': [
        {'productId': 'p-arroz', 'quantity': 1},
      ],
    });
  });

  test('la respuesta trae los avisos del cobro', () async {
    final placed = await repository(
      (_) async => json(201, {
        ...order,
        'notices': ['Solo quedaba 1 de Sal 1 kg para regalo'],
      }),
    ).place('t', addressId: 'x', lines: const []);

    expect(placed.notices, ['Solo quedaba 1 de Sal 1 kg para regalo']);
    // Sin el campo (Mis pedidos, un servidor anterior), ninguno.
    expect(Order.fromJson(order).notices, isEmpty);
  });

  test('la respuesta trae los precios que cambiaron', () async {
    final placed = await repository(
      (_) async => json(201, {
        ...order,
        'priceChanges': [
          {
            'productId': 'p-arroz',
            'name': 'Arroz',
            'shownUnitPrice': '3.5',
            'unitPrice': '3.9',
          },
        ],
      }),
    ).place('t', addressId: 'x', lines: const []);

    final change = placed.priceChanges.single;
    expect(change.name, 'Arroz');
    expect((change.shownUnitPriceCents, change.unitPriceCents), (350, 390));
  });

  test('con lineTotal, el cambio llega por el total de la línea', () async {
    final placed = await repository(
      (_) async => json(201, {
        ...order,
        'priceChanges': [
          {
            'productId': 'p-arroz',
            'name': 'Arroz',
            'shownLineTotal': '24.9',
            'lineTotal': '49.8',
          },
        ],
      }),
    ).place('t', addressId: 'x', lines: const []);

    final change = placed.priceChanges.single;
    expect((change.shownLineTotalCents, change.lineTotalCents), (2490, 4980));
    expect(change.shownUnitPriceCents, isNull);
  });

  test('quote manda los ítems y lee la respuesta', () async {
    final sent = <http.Request>[];
    final repo = repository((request) async {
      sent.add(request);
      return json(200, {
        'lines': [
          {
            'productId': 'p-arroz',
            'product': {'id': 'p-arroz', 'name': 'Arroz', 'imageUrl': null},
            'quantity': 2,
            'listUnitPrice': '24.9',
            'unitPrice': '24.9',
            'lineTotal': '24.9',
            'isGift': false,
            'promotions': [
              {'label': '2x1', 'saved': '24.9'},
            ],
          },
          {
            'productId': 'p-sal',
            'product': {'id': 'p-sal', 'name': 'Sal 1 kg', 'imageUrl': null},
            'quantity': 1,
            'listUnitPrice': '1.5',
            'unitPrice': '0',
            'lineTotal': '0',
            'isGift': true,
            'promotions': [
              {'label': 'Regalo: Sal 1 kg', 'saved': '1.5'},
            ],
          },
        ],
        'subtotal': '49.8',
        'discount': '24.9',
        'total': '24.9',
        'notices': ['Solo quedaba 1 de Sal 1 kg para regalo'],
      });
    });

    final quote = await repo.quote([
      (productId: 'p-arroz', quantity: 2),
    ], idToken: 'el-token');
    await repo.quote([(productId: 'p-arroz', quantity: 2)]);

    expect(sent.first.url.path, '/orders/quote');
    expect(sent.first.headers['authorization'], 'Bearer el-token');
    // Sin sesión, sin token: las promociones de todos.
    expect(sent.last.headers.containsKey('authorization'), isFalse);
    expect(jsonDecode(sent.first.body), {
      'items': [
        {'productId': 'p-arroz', 'quantity': 2},
      ],
    });
    expect(
      (quote.subtotalCents, quote.discountCents, quote.totalCents),
      (4980, 2490, 2490),
    );
    expect(quote.lineOf('p-arroz')?.lineTotalCents, 2490);
    expect([for (final gift in quote.gifts) gift.name], ['Sal 1 kg']);
    expect(quote.notices, ['Solo quedaba 1 de Sal 1 kg para regalo']);
  });

  test('sin stock: el 409 llega con el mensaje del servidor', () {
    expect(
      repository(
        (_) async => json(409, {
          'statusCode': 409,
          'message': 'Stock insuficiente: Aceite tiene 1 unidad',
        }),
      ).place('t', addressId: 'x', lines: const []),
      throwsA(
        isA<ApiFailure>()
            .having((f) => f.status, 'status', 409)
            .having(
              (f) => f.message,
              'message',
              'Stock insuficiente: Aceite tiene 1 unidad',
            ),
      ),
    );
  });

  test('mis pedidos: GET /orders/mine paginado', () async {
    late http.Request sent;
    final page = await repository((request) async {
      sent = request;
      return json(200, {
        'data': [order],
        'meta': {'total': 11, 'page': 2, 'limit': 10},
      });
    }).mine('el-token', page: 2);

    expect(sent.url.path, '/orders/mine');
    expect(sent.url.queryParameters, {'page': '2', 'limit': '10'});
    expect(sent.headers['authorization'], 'Bearer el-token');
    expect(page.total, 11);
    expectOrder(page.items.single);
  });

  test('mis pedidos: la búsqueda y los filtros van en la query', () async {
    late http.Request sent;
    await repository((request) async {
      sent = request;
      return json(200, {
        'data': <Object?>[],
        'meta': {'total': 0},
      });
    }).mine(
      'el-token',
      filter: (
        search: ' arroz ',
        progress: OrderProgress.active,
        fulfillmentType: FulfillmentType.pickup,
        from: DateTime(2026, 10, 1),
        to: DateTime(2026, 10, 15),
      ),
    );

    expect(sent.url.queryParameters, {
      'page': '1',
      'limit': '10',
      'search': 'arroz',
      'state': 'active',
      'fulfillmentType': 'pickup',
      'from': '2026-10-01',
      'to': '2026-10-15',
    });
  });

  test('un estado que la app no conoce: "algo inesperado"', () {
    expect(
      repository((_) async => json(201, {...order, 'status': 'lost'}))
          .place('t', addressId: 'x', lines: const []),
      throwsA(
        isA<ApiFailure>().having(
          (f) => f.message,
          'message',
          'El servidor respondió algo inesperado.',
        ),
      ),
    );
  });
  group('el envío', () {
    final offered = <String, Object?>{
      ...order,
      'status': 'pendingConfirmation',
      'deliveryFeeStatus': 'waitingCustomer',
      'deliveryFee': '6.2',
      'deliveryFeeEstimate': '5.9',
      'deliveryFeeOffers': [
        {
          'id': 'of-1',
          'fromCustomer': false,
          'amount': '6.2',
          'comment': null,
          'createdAt': '2026-11-20T15:00:00.000Z',
        },
        {
          'id': 'of-2',
          'fromCustomer': true,
          'amount': '5',
          'comment': 'vivo a 5 cuadras',
          'createdAt': '2026-11-20T15:05:00.000Z',
        },
      ],
      'counterOffersLeft': 2,
      'cancelReason': null,
    };

    test('el pedido trae el estado, el costo, el estimado y el historial', () {
      final read = Order.fromJson(offered);

      expect(read.deliveryFeeStatus, DeliveryFeeStatus.waitingCustomer);
      expect(read.deliveryFeeCents, 620);
      expect(read.deliveryFeeEstimateCents, 590);
      expect(read.counterOffersLeft, 2);
      expect(read.deliveryFeeOffers.last.fromCustomer, isTrue);
      expect(read.deliveryFeeOffers.last.amountCents, 500);
      expect(read.deliveryFeeOffers.last.comment, 'vivo a 5 cuadras');
      expect(read.lastStoreOffer?.id, 'of-1');
      expect(read.lastOffer?.id, 'of-2');
      expect(read.deliveryFeePending, isTrue);
      // Sin los campos (un servidor anterior): sin envío.
      expect(
        Order.fromJson(order).deliveryFeeStatus,
        DeliveryFeeStatus.notNeeded,
      );
    });

    test('quote manda la dirección y lee el envío', () async {
      final sent = <http.Request>[];
      final repo = repository((request) async {
        sent.add(request);
        return json(200, {
          'lines': <Object?>[],
          'subtotal': '0',
          'discount': '0',
          'total': '0',
          'delivery': {
            'estimate': '6.2',
            'distanceKm': 3.2,
            'outsideZone': false,
          },
        });
      });

      final quote = await repo.quote(
        const [],
        idToken: 'el-token',
        addressId: 'dir-casa',
      );

      expect(jsonDecode(sent.single.body)['addressId'], 'dir-casa');
      expect(quote.delivery, (
        estimateCents: 620,
        distanceKm: 3.2,
        outsideZone: false,
      ));
    });

    test(
      'aceptar, negociar y rechazar van a sus rutas con su cuerpo',
      () async {
        final sent = <http.Request>[];
        final repo = repository((request) async {
          sent.add(request);
          return json(200, offered);
        });

        await repo.acceptDeliveryFee('el-token', 'o-1', offerId: 'of-1');
        await repo.counterDeliveryFee(
          'el-token',
          'o-1',
          offerId: 'of-1',
          amountCents: 500,
          comment: 'vivo a 5 cuadras',
        );
        await repo.rejectDeliveryFee(
          'el-token',
          'o-1',
          offerId: 'of-2',
          then: DeliveryFeeRejection.pickup,
        );

        expect(
          [for (final r in sent) r.url.path],
          [
            '/orders/o-1/delivery-fee/accept',
            '/orders/o-1/delivery-fee/counter',
            '/orders/o-1/delivery-fee/reject',
          ],
        );
        expect(sent.every((r) => r.method == 'POST'), isTrue);
        expect(sent.first.headers['authorization'], 'Bearer el-token');
        expect(jsonDecode(sent[0].body), {'offerId': 'of-1'});
        expect(jsonDecode(sent[1].body), {
          'offerId': 'of-1',
          'amount': 5,
          'comment': 'vivo a 5 cuadras',
        });
        expect(jsonDecode(sent[2].body), {'offerId': 'of-2', 'then': 'pickup'});
      },
    );
  });
}
