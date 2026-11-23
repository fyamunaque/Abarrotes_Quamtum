import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/store/store_repository.dart';
import 'package:neils/store/store_settings.dart';

void main() {
  late List<http.Request> sent;

  HttpStoreRepository repository(Object? body, {int status = 200}) {
    sent = [];
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request);
        return http.Response.bytes(
          utf8.encode(jsonEncode(body)),
          status,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: Uri.parse('http://api.pe'),
    );
    return HttpStoreRepository(client, AuthedApi(client, () async => 'tok'));
  }

  test('GET /store: dónde y cuándo se recoge', () async {
    final store = await repository({
      'name': "Neil's Food Services",
      'address': 'Av. Arequipa 1234, Lince',
      'reference': 'Frente al parque',
      'phone': null,
      'openingHours': 'Lun a sáb de 8 a 20 h',
      'pickupInstructions': 'Muestra tu código en caja.',
      'latitude': -12.087,
      'longitude': -77,
      'deliveryBase': '3',
      'deliveryPerKm': '1.2',
      'deliveryRoadFactorPercent': 140,
      'deliveryZoneKm': 6.5,
      'freeDeliveryFrom': '150',
      'updatedAt': '2026-10-15T15:00:00.000Z',
    }).settings();

    expect(store.name, "Neil's Food Services");
    expect(store.address, 'Av. Arequipa 1234, Lince');
    expect(store.reference, 'Frente al parque');
    expect(store.phone, isNull);
    expect(store.openingHours, 'Lun a sáb de 8 a 20 h');
    expect(store.pickupInstructions, 'Muestra tu código en caja.');
    expect((store.latitude, store.longitude), (-12.087, -77.0));
    expect((store.deliveryBaseCents, store.deliveryPerKmCents), (300, 120));
    expect(store.deliveryRoadFactorPercent, 140);
    expect(store.deliveryZoneKm, 6.5);
    expect(store.freeDeliveryFromCents, 15000);
  });

  test(
    'guardar: PATCH /store con el token y los campos vacíos en null',
    () async {
      final saved =
          await repository({
            'name': "Neil's",
            'address': 'Av. Arequipa 1234',
            'reference': null,
            'phone': '987654321',
            'openingHours': null,
            'pickupInstructions': null,
            'updatedAt': '2026-10-15T15:00:00.000Z',
          }).update(
            const StoreSettings(
              name: "Neil's",
              address: 'Av. Arequipa 1234',
              phone: '987654321',
            ),
          );

      expect(sent.single.method, 'PATCH');
      expect(sent.single.url.path, '/store');
      expect(sent.single.headers['authorization'], 'Bearer tok');
      expect(jsonDecode(sent.single.body), {
        'name': "Neil's",
        'address': 'Av. Arequipa 1234',
        'reference': null,
        'phone': '987654321',
        'openingHours': null,
        'pickupInstructions': null,
        // Sin ubicación, se borra.
        'latitude': null,
        'longitude': null,
        // Sin tarifa: base y por km en 0, sin zona ni envío gratis.
        'deliveryBase': 0,
        'deliveryPerKm': 0,
        'deliveryRoadFactorPercent': 130,
        'deliveryZoneKm': null,
        'freeDeliveryFrom': null,
        // Sin aviso, se quita.
        'notice': null,
      });
      expect(saved.phone, '987654321');
    },
  );

  test('guardar la ubicación de la tienda', () async {
    await repository({
      'name': "Neil's",
      'address': 'Av. Arequipa 1234',
      'latitude': -12.087,
      'longitude': -77.039,
    }).update(
      const StoreSettings(
        name: "Neil's",
        address: 'Av. Arequipa 1234',
        latitude: -12.087,
        longitude: -77.039,
      ),
    );

    final body = jsonDecode(sent.single.body) as Map<String, Object?>;
    expect((body['latitude'], body['longitude']), (-12.087, -77.039));
  });

  test('guardar la tarifa del delivery, en soles', () async {
    await repository({'name': "Neil's", 'address': 'Av. Arequipa 1234'}).update(
      const StoreSettings(
        name: "Neil's",
        address: 'Av. Arequipa 1234',
        deliveryBaseCents: 350,
        deliveryPerKmCents: 120,
        deliveryRoadFactorPercent: 140,
        deliveryZoneKm: 6.5,
        freeDeliveryFromCents: 15000,
      ),
    );

    final body = jsonDecode(sent.single.body) as Map<String, Object?>;
    expect(
      [
        body['deliveryBase'],
        body['deliveryPerKm'],
        body['deliveryRoadFactorPercent'],
        body['deliveryZoneKm'],
        body['freeDeliveryFrom'],
      ],
      [3.5, 1.2, 140, 6.5, 150],
    );
  });

  test('un servidor anterior, sin tarifa', () async {
    final store = await repository({
      'name': "Neil's",
      'address': 'Av. Arequipa 1234',
    }).settings();

    expect((store.deliveryBaseCents, store.deliveryPerKmCents), (0, 0));
    expect(store.deliveryRoadFactorPercent, 130);
    expect((store.deliveryZoneKm, store.freeDeliveryFromCents), (null, null));
  });

  test('el aviso de arriba, de ida y vuelta', () async {
    final store = await repository({
      'name': "Neil's",
      'address': 'Av. Arequipa 1234',
      'notice': {
        'text': 'Usa el código VERANO-10',
        'target': {'type': 'promotions', 'id': null, 'search': null},
      },
    }).settings();
    expect(store.notice, (
      text: 'Usa el código VERANO-10',
      target: const StoreLink(StoreLinkType.promotions),
    ));

    await repository({'name': "Neil's", 'address': 'Av. Arequipa 1234'}).update(
      const StoreSettings(
        name: "Neil's",
        address: 'Av. Arequipa 1234',
        notice: (
          text: 'Quesos frescos',
          target: StoreLink(StoreLinkType.search, search: 'queso'),
        ),
      ),
    );
    final body = jsonDecode(sent.single.body) as Map<String, Object?>;
    expect(body['notice'], {
      'text': 'Quesos frescos',
      'target': {'type': 'search', 'search': 'queso'},
    });

    // Un servidor anterior, sin aviso.
    final old = await repository({
      'name': "Neil's",
      'address': 'Av. Arequipa 1234',
    }).settings();
    expect(old.notice, isNull);
  });

  test('una respuesta sin esa forma es un ApiFailure', () async {
    await expectLater(
      repository({'nombre': 'x'}).settings(),
      throwsA(isA<ApiFailure>()),
    );
  });
}
