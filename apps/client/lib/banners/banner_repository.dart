import '../common/api_client.dart';
import 'store_banner.dart';

/// Los banners que muestra la tienda (sin cuenta).
abstract interface class BannerRepository {
  /// `GET /banners/active`: los vigentes, el carrusel primero y en su orden.
  Future<List<StoreBanner>> active();
}

class HttpBannerRepository implements BannerRepository {
  HttpBannerRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<StoreBanner>> active() async {
    final json = await _api.get(
      '/banners/active',
      fallback: 'No se pudieron cargar los banners.',
    );
    return decodeResponse(
      () => [
        for (final banner in (json! as Map)['data'] as List)
          StoreBanner.fromJson(banner),
      ],
    );
  }
}
