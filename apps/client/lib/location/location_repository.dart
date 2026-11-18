import 'package:geolocator/geolocator.dart';

/// Un punto en el mapa.
typedef GeoPoint = ({double latitude, double longitude});

/// No se pudo leer la ubicación: sin permiso, con el GPS apagado o sin
/// respuesta. [message] es para la persona.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

/// La ubicación actual del dispositivo.
abstract interface class LocationRepository {
  /// Pide el permiso si hace falta. Lanza [LocationUnavailable] si no se
  /// puede.
  Future<GeoPoint> current();
}

/// [LocationRepository] con el paquete geolocator (Android y web: en la web,
/// el navegador solo da la ubicación en una página con HTTPS o en
/// `localhost`).
class GeolocatorLocationRepository implements LocationRepository {
  GeolocatorLocationRepository({GeolocatorPlatform? platform})
    : _platform = platform ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _platform;

  static const _unavailable = LocationUnavailable(
    'No pudimos leer tu ubicación: revisa el permiso de ubicación',
  );

  @override
  Future<GeoPoint> current() async {
    try {
      if (!await _platform.isLocationServiceEnabled()) throw _unavailable;
      var permission = await _platform.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _platform.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        throw _unavailable;
      }
      final position = await _platform
          .getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          )
          .timeout(const Duration(seconds: 20));
      return (latitude: position.latitude, longitude: position.longitude);
    } on LocationUnavailable {
      rethrow;
    } catch (_) {
      throw _unavailable;
    }
  }
}
