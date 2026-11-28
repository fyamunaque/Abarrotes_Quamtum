import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/banners/banner_providers.dart';
import 'package:neils/banners/banner_repository.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/common/api_client.dart';

import '../fakes.dart';

/// Los banners de la tienda contra `GET /banners/active` de apps/server.
void main() {
  const panelJson = {
    'id': 'b-1',
    'name': 'Semana del embutido',
    'placement': 'carousel',
    'desktopImage': '/images/banners/b-1/a.jpg',
    'phoneImage': null,
    'target': {'type': 'promotions', 'id': null, 'search': null},
    'startDate': '2026-11-23',
    'endDate': '2026-11-30',
    'active': true,
    'position': 0,
    'status': 'scheduled',
    'targetMissing': true,
  };

  test('un banner de ida y vuelta', () {
    final banner = StoreBanner.fromJson(panelJson);

    expect(banner.id, 'b-1');
    expect(banner.placement, BannerPlacement.carousel);
    expect(banner.desktopImageUrl, '/images/banners/b-1/a.jpg');
    expect(banner.phoneImageUrl, isNull);
    expect(banner.target, const StoreLink(StoreLinkType.promotions));
    expect((banner.startDay, banner.endDay), ('2026-11-23', '2026-11-30'));
    expect(banner.status, BannerStatus.scheduled);
    expect(banner.targetMissing, isTrue);

    // El de la tienda no trae estado ni días: vigente.
    final public = StoreBanner.fromJson({
      'id': 'b-2',
      'name': 'Delivery',
      'placement': 'middle',
      'desktopImage': '/images/banners/b-2/a.jpg',
      'phoneImage': '/images/banners/b-2/b.jpg',
      'target': {'type': 'catalog', 'id': null, 'search': null},
    });
    expect(public.status, BannerStatus.active);
    expect(public.active, isTrue);
    expect(public.targetMissing, isFalse);
    expect(public.placement, BannerPlacement.middle);
  });

  test('GET /banners/active', () async {
    late http.Request sent;
    final repository = HttpBannerRepository(
      ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'data': [panelJson],
              }),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
        baseUrl: Uri.parse('http://api.pe'),
      ),
    );

    final banners = await repository.active();

    expect(sent.url.path, '/banners/active');
    expect(sent.headers['authorization'], isNull);
    expect(banners.single.name, 'Semana del embutido');
  });

  test('si GET /banners/active falla, ninguno', () async {
    final container = ProviderContainer.test(
      overrides: [
        bannerRepositoryProvider.overrideWithValue(
          FakeBannerRepository()..failure = const ApiFailure('Sin red'),
        ),
      ],
    );

    expect(await container.read(activeBannersProvider.future), isEmpty);
  });
}
