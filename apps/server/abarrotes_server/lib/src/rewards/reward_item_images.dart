import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../common/photos.dart';

/// Las fotos de los premios: [Photos] en la carpeta `rewards`, como
/// `ProductImages` con las de los productos. Se ven en tarjetas, así que se
/// guardan de hasta [maxSide] px por lado. En `RewardItem.imageUrl` va
/// `/images/rewards/<id>/<archivo>.jpg`.
class RewardItemImages {
  RewardItemImages({Random? random})
    : _photos = Photos(folder: 'rewards', maxSide: maxSide, random: random);

  final Photos _photos;

  /// El comienzo de la URL de una foto subida (y de la ruta que la sirve).
  static const urlPrefix = '/images/rewards/';

  /// El lado más largo de la foto guardada.
  static const maxSide = 800;

  /// Si [url] es de una foto subida aquí (y no una URL externa).
  static bool isStored(String? url) => url != null && url.startsWith(urlPrefix);

  /// La foto lista para guardar ([Photos.processPhoto]), de hasta [maxSide].
  static Uint8List process(Uint8List bytes) =>
      Photos.processPhoto(bytes, maxSide: maxSide);

  /// Guarda [jpeg] como una foto nueva del premio y devuelve su URL.
  Future<String> store(Session session, UuidValue itemId, Uint8List jpeg) =>
      _photos.store(session, itemId, jpeg);

  /// La foto [file] del premio, o null si no existe.
  Future<Uint8List?> read(Session session, String itemId, String file) =>
      _photos.read(session, itemId, file);

  /// Borra la foto de [url] si es una subida aquí.
  Future<void> delete(Session session, String? url) =>
      _photos.delete(session, url);
}
