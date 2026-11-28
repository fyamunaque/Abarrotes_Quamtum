import 'store_link.dart';

/// Dónde va un banner: el carrusel de arriba o entre los estantes.
enum BannerPlacement { carousel, middle }

/// Su estado de hoy, según el interruptor y sus días.
enum BannerStatus { scheduled, active, expired, disabled }

/// Sus dos imágenes; el nombre va tal cual en la ruta de la imagen.
enum BannerVariant { desktop, phone }

/// Un banner de la portada, como lo mandan `GET /banners/active` (la tienda)
/// y `GET /banners` (el panel, que suma sus días, su estado y si su destino ya
/// no existe). Las imágenes son rutas relativas al servidor
/// (`/images/banners/…`), como las fotos de productos.
class StoreBanner {
  const StoreBanner({
    required this.id,
    required this.name,
    required this.placement,
    this.desktopImageUrl,
    this.phoneImageUrl,
    required this.target,
    this.startDay,
    this.endDay,
    this.active = true,
    this.position = 0,
    this.status = BannerStatus.active,
    this.targetMissing = false,
  });

  factory StoreBanner.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'name': final String name,
      'placement': final String placement,
      'target': final Object target,
    } =>
      StoreBanner(
        id: id,
        name: name,
        placement:
            BannerPlacement.values.asNameMap()[placement] ??
            (throw FormatException('Lugar desconocido', placement)),
        desktopImageUrl: (json as Map)['desktopImage'] as String?,
        phoneImageUrl: json['phoneImage'] as String?,
        target: StoreLink.fromJson(target),
        startDay: json['startDate'] as String?,
        endDay: json['endDate'] as String?,
        // La tienda solo recibe los vigentes, sin estos campos.
        active: json['active'] as bool? ?? true,
        position: json['position'] as int? ?? 0,
        status: switch (json['status']) {
          final String name =>
            BannerStatus.values.asNameMap()[name] ?? BannerStatus.active,
          _ => BannerStatus.active,
        },
        targetMissing: json['targetMissing'] == true,
      ),
    _ => throw FormatException('No es un banner', json),
  };

  final String id;

  /// Para el panel y para lectores de pantalla.
  final String name;
  final BannerPlacement placement;

  /// Marco 4:1; sin ella no se muestra.
  final String? desktopImageUrl;

  /// Marco 4:3, opcional: sin ella, el teléfono muestra la de escritorio.
  final String? phoneImageUrl;
  final StoreLink target;

  /// Los días en que sale (AAAA-MM-DD, ambos incluidos), o null.
  final String? startDay;
  final String? endDay;
  final bool active;
  final int position;
  final BannerStatus status;

  /// Si lleva a una categoría o un producto que ya no existe (no sale en la
  /// tienda).
  final bool targetMissing;

  String? imageOf(BannerVariant variant) => switch (variant) {
    BannerVariant.desktop => desktopImageUrl,
    BannerVariant.phone => phoneImageUrl,
  };
}
