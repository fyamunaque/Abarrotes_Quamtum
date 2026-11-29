import '../../banners/store_banner.dart';
import '../../banners/store_link.dart';
import '../../common/api_client.dart';

/// Lo que se escribe de un banner en el formulario: su nombre, dónde va, a
/// dónde lleva y sus días (AAAA-MM-DD, opcionales).
typedef BannerDraft = ({
  String name,
  BannerPlacement placement,
  StoreLink target,
  String? startDay,
  String? endDay,
});

/// Los banners desde el panel (con `promotions.manage`). Los errores salen
/// como `ApiFailure` con el motivo (p. ej. 400 "Sube la imagen de
/// escritorio").
abstract interface class AdminBannerRepository {
  /// Todos, el carrusel primero y cada lugar en su orden.
  Future<List<StoreBanner>> list();

  /// Lo crea apagado y al final de su lugar, con las URL externas de
  /// [imageUrls] como sus imágenes.
  Future<StoreBanner> create(
    BannerDraft draft, {
    Map<BannerVariant, String> imageUrls = const {},
  });

  /// Guarda todo lo del formulario (un día en null lo borra) y si está
  /// [active]. Cada URL de [imageUrls] reemplaza a esa imagen; las que no
  /// vienen quedan como estaban.
  Future<StoreBanner> update(
    String id, {
    required BannerDraft draft,
    required bool active,
    Map<BannerVariant, String> imageUrls = const {},
  });

  Future<void> delete(String id);

  /// Ordena los de [placement] como [ids] (todos los de ese lugar).
  Future<List<StoreBanner>> reorder(
    BannerPlacement placement,
    List<String> ids,
  );

  /// Le pone la imagen [variant]; el servidor la achica y reemplaza a la que
  /// tenía.
  Future<StoreBanner> uploadImage(
    String id,
    BannerVariant variant,
    List<int> bytes, {
    required String contentType,
  });

  /// Le quita la imagen [variant]; sin la de escritorio, queda apagado.
  Future<StoreBanner> removeImage(String id, BannerVariant variant);
}

class HttpAdminBannerRepository implements AdminBannerRepository {
  HttpAdminBannerRepository(this._api);

  final AuthedApi _api;

  String _path(String id) => '/banners/${Uri.encodeComponent(id)}';

  Map<String, Object?> _body(
    BannerDraft draft,
    Map<BannerVariant, String> imageUrls,
  ) => {
    'name': draft.name,
    'placement': draft.placement.name,
    'target': draft.target.toJson(),
    'startDate': draft.startDay,
    'endDate': draft.endDay,
    // desktopImage y phoneImage, solo las que cambian.
    for (final MapEntry(key: variant, value: url) in imageUrls.entries)
      '${variant.name}Image': url,
  };

  List<StoreBanner> _list(Object? json) => [
    for (final banner in (json! as Map)['data'] as List)
      StoreBanner.fromJson(banner),
  ];

  @override
  Future<List<StoreBanner>> list() async {
    final json = await _api.get(
      '/banners',
      fallback: 'No se pudieron cargar los banners.',
    );
    return decodeResponse(() => _list(json));
  }

  @override
  Future<StoreBanner> create(
    BannerDraft draft, {
    Map<BannerVariant, String> imageUrls = const {},
  }) async {
    final json = await _api.post(
      '/banners',
      _body(draft, imageUrls),
      fallback: 'No se pudo crear el banner.',
    );
    return decodeResponse(() => StoreBanner.fromJson(json));
  }

  @override
  Future<StoreBanner> update(
    String id, {
    required BannerDraft draft,
    required bool active,
    Map<BannerVariant, String> imageUrls = const {},
  }) async {
    final json = await _api.patch(_path(id), {
      ..._body(draft, imageUrls),
      'active': active,
    }, fallback: 'No se pudo guardar el banner.');
    return decodeResponse(() => StoreBanner.fromJson(json));
  }

  @override
  Future<void> delete(String id) =>
      _api.delete(_path(id), fallback: 'No se pudo borrar el banner.');

  @override
  Future<List<StoreBanner>> reorder(
    BannerPlacement placement,
    List<String> ids,
  ) async {
    final json = await _api.post('/banners/reorder', {
      'placement': placement.name,
      'ids': ids,
    }, fallback: 'No se pudo cambiar el orden.');
    return decodeResponse(() => _list(json));
  }

  @override
  Future<StoreBanner> uploadImage(
    String id,
    BannerVariant variant,
    List<int> bytes, {
    required String contentType,
  }) async {
    final json = await _api.putBytes(
      '${_path(id)}/image/${variant.name}',
      bytes,
      contentType: contentType,
      fallback: 'No se pudo subir la imagen.',
    );
    return decodeResponse(() => StoreBanner.fromJson(json));
  }

  @override
  Future<StoreBanner> removeImage(String id, BannerVariant variant) async {
    final json = await _api.delete(
      '${_path(id)}/image/${variant.name}',
      fallback: 'No se pudo quitar la imagen.',
    );
    return decodeResponse(() => StoreBanner.fromJson(json));
  }
}
