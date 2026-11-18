import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/users/address_book_delivery.dart';
import 'package:abarrotes_server/src/users/address_book_service.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/promotions_setup.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('El pedido con la dirección guardada', (sessionBuilder, _) {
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
    });

    Future<CustomerAddress> save(User user, CustomerAddress address) =>
        book.create(session, user, address);

    Future<CustomerAddress> home(User user) => save(
      user,
      CustomerAddress(
        userId: user.id!,
        kind: AddressKind.home,
        line: 'Av. Arequipa 1234, Lince',
        details: 'Dpto 402',
        reference: 'Frente al parque',
        latitude: -12.0853,
        longitude: -77.0346,
      ),
    );

    Future<CustomerAddress> work(User user) => save(
      user,
      CustomerAddress(
        userId: user.id!,
        kind: AddressKind.work,
        line: 'Av. Javier Prado Este 2465, San Borja',
        details: 'Piso 3',
      ),
    );

    Future<ApiResult> place(Map<String, Object?> body) =>
        client.post('/orders', {
          ...body,
          'items': [
            {'productId': rice.id.toString(), 'quantity': 1},
          ],
        }, as: 'uid-ana');

    Future<Order> stored(Object? id) async => (await Order.db.findById(
      session,
      UuidValue.withValidation(id! as String),
    ))!;

    test('pedir con addressId copia la dirección', () async {
      await home(ana);
      final office = await work(ana);

      final (status, body) = await place({'addressId': office.id.toString()});

      expect(status, 201);
      expect(body['deliveryAddress'], 'Av. Javier Prado Este 2465, San Borja');
      expect(body['deliveryAddressLabel'], 'Trabajo');
      expect(body['deliveryDetails'], 'Piso 3');
      expect(body['deliveryReference'], isNull);
    });

    test('sin addressId usa la principal', () async {
      await home(ana);
      await work(ana);

      final (status, body) = await place({'fulfillmentType': 'delivery'});

      expect(status, 201);
      expect(body['deliveryAddressLabel'], 'Casa');
      expect(body['deliveryReference'], 'Frente al parque');
      final order = await stored(body['id']);
      expect(
        (order.deliveryLatitude, order.deliveryLongitude),
        (-12.0853, -77.0346),
      );
    });

    test('editar o borrar la dirección después no cambia el pedido', () async {
      final casa = await home(ana);
      final (_, body) = await place({'addressId': casa.id.toString()});

      await book.update(
        session,
        ana,
        casa.id!,
        edit: (current) => current.copyWith(line: 'Otra calle 9'),
      );
      await book.delete(session, ana, casa.id!);

      final order = await stored(body['id']);
      expect(order.deliveryAddress, 'Av. Arequipa 1234, Lince');
      expect(order.deliveryDetails, 'Dpto 402');
    });

    test('una dirección borrada o de otro cliente es 400', () async {
      final casa = await home(ana);
      final beto = await insertUser(session, 'uid-beto');
      final his = await home(beto);
      await book.delete(session, ana, casa.id!);

      for (final id in [casa.id, his.id]) {
        final (status, body) = await place({'addressId': id.toString()});
        expect(status, 400);
        expect(body['message'], 'Esa dirección ya no existe');
      }
      expect(await Order.db.count(session), 0);
    });

    test('sin direcciones ni texto es 400', () async {
      final (status, body) = await place({'fulfillmentType': 'delivery'});

      expect(status, 400);
      expect(body['message'], 'Agrega una dirección de entrega');
    });

    test('una app anterior manda la dirección en texto', () async {
      await home(ana);

      final (status, body) = await place({'deliveryAddress': 'Av. Brasil 100'});

      expect(status, 201);
      expect(body['deliveryAddress'], 'Av. Brasil 100');
      expect(body['deliveryAddressLabel'], isNull);
    });

    test('con recojo, addressId no se copia', () async {
      final casa = await home(ana);

      final (status, body) = await place({
        'fulfillmentType': 'pickup',
        'addressId': casa.id.toString(),
      });

      expect(status, 201);
      expect(body['deliveryAddress'], isNull);
      expect(body['deliveryAddressLabel'], isNull);
      expect((await stored(body['id'])).deliveryLatitude, isNull);
    });

    test('la ubicación del pedido solo va al personal', () async {
      await home(ana);
      final (_, mine) = await place({});

      expect(mine.containsKey('deliveryLocation'), isFalse);
      final (status, page) = await client.get('/orders', as: 'uid-staff');
      expect(status, 200);
      final listed = (page['data'] as List).single as Map;
      expect(listed['deliveryLocation'], {
        'latitude': -12.0853,
        'longitude': -77.0346,
      });
    });
  });
}
