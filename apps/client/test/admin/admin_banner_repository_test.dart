import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/admin/banners/admin_banner_repository.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/common/api_client.dart';

/// Los banners del panel contra `banners_routes.dart` de apps/server.
void main() {
  late List<http.Request> sent;

  const banner = {
    'id': 'b-1',
    'name': 'Semana del embutido',
    'placement': 'carousel',
    'desktopImage': null,
    'phoneImage': null,
    'target': {'type': 'category', 'id': 'cat-1', 'search': null},
    'startDate': null,
    'endDate': null,
    'active': false,
    'position': 0,
    'status': 'disabled',
    'targetMissing': false,
  };

  HttpAdminBannerRepository repository() {
    sent = [];
    return HttpAdminBannerRepository(
      AuthedApi(
        ApiClient(
          MockClient((request) async {
            sent.add(request);
            final body = switch ((request.method, request.url.path)) {
              ('DELETE', '/banners/b-1') => null,
              ('GET', _) || ('POST', '/banners/reorder') => {
                'data': [banner],
              },
              _ => banner,
            };
            return body == null
                ? http.Response('', 204)
                : http.Response.bytes(
                    utf8.encode(jsonEncode(body)),
                    request.method == 'POST' && request.url.path == '/banners'
                        ? 201
                        : 200,
                    headers: {'content-type': 'application/json'},
                  );
          }),
          baseUrl: Uri.parse('http://api.pe'),
        ),
        () async => 'token-staff',
      ),
    );
  }

  test('las rutas, los métodos y los cuerpos', () async {
    final repo = repository();
    const draft = (
      name: 'Semana del embutido',
      placement: BannerPlacement.carousel,
      target: StoreLink(StoreLinkType.category, id: 'cat-1'),
      startDay: '2026-11-23',
      endDay: null,
    );

    final list = await repo.list();
    await repo.create(draft);
    await repo.update('b-1', draft: draft, active: true);
    await repo.reorder(BannerPlacement.carousel, ['b-2', 'b-1']);
    await repo.uploadImage('b-1', BannerVariant.phone, [
      1,
      2,
      3,
    ], contentType: 'image/png');
    await repo.removeImage('b-1', BannerVariant.desktop);
    await repo.delete('b-1');

    expect(list.single.target.id, 'cat-1');
    expect(
      [for (final r in sent) '${r.method} ${r.url.path}'],
      [
        'GET /banners',
        'POST /banners',
        'PATCH /banners/b-1',
        'POST /banners/reorder',
        'PUT /banners/b-1/image/phone',
        'DELETE /banners/b-1/image/desktop',
        'DELETE /banners/b-1',
      ],
    );
    expect(jsonDecode(sent[1].body), {
      'name': 'Semana del embutido',
      'placement': 'carousel',
      'target': {'type': 'category', 'id': 'cat-1'},
      'startDate': '2026-11-23',
      'endDate': null,
    });
    expect(jsonDecode(sent[2].body), {
      'name': 'Semana del embutido',
      'placement': 'carousel',
      'target': {'type': 'category', 'id': 'cat-1'},
      'startDate': '2026-11-23',
      'endDate': null,
      'active': true,
    });
    expect(jsonDecode(sent[3].body), {
      'placement': 'carousel',
      'ids': ['b-2', 'b-1'],
    });
    expect(sent[4].headers['content-type'], 'image/png');
    expect(sent[4].bodyBytes, [1, 2, 3]);
    expect(sent.first.headers['authorization'], 'Bearer token-staff');
  });

  test('las URL de las imágenes van en crear y en guardar', () async {
    final repo = repository();
    const draft = (
      name: 'Semana del embutido',
      placement: BannerPlacement.carousel,
      target: StoreLink(StoreLinkType.promotions),
      startDay: null,
      endDay: null,
    );

    await repo.create(
      draft,
      imageUrls: {BannerVariant.desktop: 'https://cdn.pe/a.jpg'},
    );
    await repo.update(
      'b-1',
      draft: draft,
      active: true,
      imageUrls: {BannerVariant.phone: 'https://cdn.pe/b.jpg'},
    );

    final created = jsonDecode(sent[0].body) as Map;
    expect(created['desktopImage'], 'https://cdn.pe/a.jpg');
    expect(created.containsKey('phoneImage'), isFalse);
    final saved = jsonDecode(sent[1].body) as Map;
    expect(saved['phoneImage'], 'https://cdn.pe/b.jpg');
    expect(saved.containsKey('desktopImage'), isFalse);
  });
}
