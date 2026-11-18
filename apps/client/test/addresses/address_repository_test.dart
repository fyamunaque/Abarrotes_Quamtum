import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/addresses/address.dart';
import 'package:neils/addresses/address_repository.dart';
import 'package:neils/common/api_client.dart';

/// Las direcciones guardadas contra el JSON de apps/server
/// (`users/addresses_routes.dart`), con un cliente HTTP simulado.
void main() {
  late List<http.Request> sent;

  HttpAddressRepository repository(Object? Function(http.Request) respond) {
    sent = [];
    return HttpAddressRepository(
      AuthedApi(
        ApiClient(
          MockClient((request) async {
            sent.add(request);
            final body = respond(request);
            return body == null
                ? http.Response('', 204)
                : http.Response.bytes(
                    utf8.encode(jsonEncode(body)),
                    request.method == 'POST' ? 201 : 200,
                    headers: {'content-type': 'application/json'},
                  );
          }),
          baseUrl: Uri.parse('http://api.pe'),
        ),
        () async => 'token-ana',
      ),
    );
  }

  const casa = {
    'id': 'a-1',
    'kind': 'home',
    'name': null,
    'line': 'Av. Arequipa 1234, Lince',
    'details': 'Dpto 402',
    'reference': 'Frente al parque',
    'latitude': -12.0853,
    'longitude': -77.0346,
    'isDefault': true,
  };

  test('una dirección de ida y vuelta, con su nombre', () {
    final address = CustomerAddress.fromJson(casa);

    expect(address.kind, AddressKind.home);
    expect(address.label, 'Casa');
    expect(address.hasLocation, isTrue);
    expect(address.isDefault, isTrue);
    expect(address.toBody(), {
      'kind': 'home',
      'name': null,
      'line': 'Av. Arequipa 1234, Lince',
      'details': 'Dpto 402',
      'reference': 'Frente al parque',
      'latitude': -12.0853,
      'longitude': -77.0346,
    });
    final work = CustomerAddress.fromJson({
      ...casa,
      'kind': 'work',
      'latitude': null,
      'longitude': null,
    });
    expect(work.label, 'Trabajo');
    expect(work.hasLocation, isFalse);
    final other = CustomerAddress.fromJson({
      ...casa,
      'kind': 'other',
      'name': 'Casa de mamá',
    });
    expect(other.label, 'Casa de mamá');
  });

  test('las rutas, los métodos y el body', () async {
    final repo = repository(
      (request) => request.method == 'DELETE'
          ? null
          : request.method == 'GET'
          ? [casa]
          : casa,
    );

    final list = await repo.list();
    await repo.create(CustomerAddress.fromJson(casa));
    await repo.update(CustomerAddress.fromJson(casa));
    await repo.makeDefault('a-1');
    await repo.delete('a-1');

    expect(list.single.line, 'Av. Arequipa 1234, Lince');
    expect(
      [for (final r in sent) '${r.method} ${r.url.path}'],
      [
        'GET /users/me/addresses',
        'POST /users/me/addresses',
        'PATCH /users/me/addresses/a-1',
        'PATCH /users/me/addresses/a-1',
        'DELETE /users/me/addresses/a-1',
      ],
    );
    expect(jsonDecode(sent[1].body), CustomerAddress.fromJson(casa).toBody());
    expect(jsonDecode(sent[3].body), {'isDefault': true});
    expect(sent.first.headers['authorization'], 'Bearer token-ana');
  });
}
