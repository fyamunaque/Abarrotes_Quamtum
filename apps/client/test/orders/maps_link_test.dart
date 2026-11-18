import 'package:flutter_test/flutter_test.dart';
import 'package:neils/orders/maps_link.dart';

/// "Ver en Maps": la ruta desde la tienda, o la búsqueda sin ella.
void main() {
  const address = 'Av. Arequipa 1234, Lince';

  test('con la tienda y la ubicación: la ruta de la tienda al punto', () {
    final uri = mapsLink(
      storeLatitude: -12.087,
      storeLongitude: -77.039,
      address: address,
      latitude: -12.0853,
      longitude: -77.0346,
    );

    expect(
      uri.toString(),
      'https://www.google.com/maps/dir/?api=1'
      '&origin=-12.087%2C-77.039&destination=-12.0853%2C-77.0346',
    );
  });

  test('con la tienda, sin ubicación: la ruta a la dirección, codificada', () {
    final uri = mapsLink(
      storeLatitude: -12.087,
      storeLongitude: -77.039,
      address: address,
    );

    expect(uri.path, '/maps/dir/');
    expect(uri.queryParameters, {
      'api': '1',
      'origin': '-12.087,-77.039',
      'destination': address,
    });
    expect(uri.toString(), endsWith('destination=Av.+Arequipa+1234%2C+Lince'));
  });

  test('sin la tienda: busca el punto', () {
    final uri = mapsLink(
      address: address,
      latitude: -12.0853,
      longitude: -77.0346,
    );

    expect(
      uri.toString(),
      'https://www.google.com/maps/search/?api=1&query=-12.0853%2C-77.0346',
    );
  });

  test('sin la tienda ni la ubicación: busca la dirección', () {
    final uri = mapsLink(address: address);

    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters, {'api': '1', 'query': address});
  });

  test('media coordenada no cuenta', () {
    final uri = mapsLink(
      storeLatitude: -12.087,
      address: address,
      latitude: -12.0853,
    );

    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters['query'], address);
  });
}
