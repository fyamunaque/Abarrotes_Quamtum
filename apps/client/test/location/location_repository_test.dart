import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:neils/location/location_repository.dart';

/// La ubicación del GPS, con una plataforma de geolocator falsa.
void main() {
  test('con permiso, la posición actual', () async {
    final repository = GeolocatorLocationRepository(
      platform: _FakeGeolocator(permission: LocationPermission.whileInUse),
    );

    final point = await repository.current();

    expect((point.latitude, point.longitude), (-12.0853, -77.0346));
  });

  test('sin permiso, lo dice', () async {
    final repository = GeolocatorLocationRepository(
      platform: _FakeGeolocator(permission: LocationPermission.deniedForever),
    );

    expect(
      repository.current,
      throwsA(
        isA<LocationUnavailable>().having(
          (e) => e.message,
          'message',
          'No pudimos leer tu ubicación: revisa el permiso de ubicación',
        ),
      ),
    );
  });

  test('con el GPS apagado, lo dice', () async {
    final repository = GeolocatorLocationRepository(
      platform: _FakeGeolocator(
        permission: LocationPermission.whileInUse,
        serviceEnabled: false,
      ),
    );

    expect(repository.current, throwsA(isA<LocationUnavailable>()));
  });
}

class _FakeGeolocator extends GeolocatorPlatform {
  _FakeGeolocator({required this.permission, this.serviceEnabled = true});

  final LocationPermission permission;
  final bool serviceEnabled;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => permission;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => Position(
    latitude: -12.0853,
    longitude: -77.0346,
    timestamp: DateTime.utc(2026, 11, 18),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}
