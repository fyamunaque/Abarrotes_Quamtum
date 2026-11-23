import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../common/photos.dart';

/// Las dos imágenes de un banner.
enum BannerVariant { desktop, phone }

/// Las imágenes subidas de los banners, con el servicio de fotos que usan
/// productos y categorías: la de escritorio (marco 4:1) hasta 1920 px y la de
/// teléfono (marco 4:3) hasta 1080, por su lado más largo.
class BannerImages {
  BannerImages({Random? random})
    : _photos = Photos(
        folder: 'banners',
        maxSide: maxSideOf[BannerVariant.desktop]!,
        random: random,
      );

  final Photos _photos;

  /// El comienzo de la URL de una imagen subida (y de la ruta que la sirve).
  static const urlPrefix = '/images/banners/';

  /// El lado más largo de cada imagen guardada.
  static const maxSideOf = {
    BannerVariant.desktop: 1920,
    BannerVariant.phone: 1080,
  };

  /// La imagen lista para guardar ([Photos.processPhoto]), de hasta
  /// [maxSideOf] según [variant].
  Uint8List process(Uint8List bytes, BannerVariant variant) =>
      Photos.processPhoto(bytes, maxSide: maxSideOf[variant]!);

  /// Guarda [jpeg] como una imagen nueva del banner y devuelve su URL.
  Future<String> store(Session session, UuidValue bannerId, Uint8List jpeg) =>
      _photos.store(session, bannerId, jpeg);

  /// La imagen [file] del banner, o null si no existe.
  Future<Uint8List?> read(Session session, String bannerId, String file) =>
      _photos.read(session, bannerId, file);

  /// Borra la imagen de [url] si es una subida aquí.
  Future<void> delete(Session session, String? url) =>
      _photos.delete(session, url);
}
