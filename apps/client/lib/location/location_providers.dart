import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'location_repository.dart';

/// La ubicación del dispositivo. Los tests lo reemplazan por una falsa.
final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => GeolocatorLocationRepository(),
);
