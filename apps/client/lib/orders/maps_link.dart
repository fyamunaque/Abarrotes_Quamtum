/// El enlace de "Ver en Maps" para un pedido a domicilio. Con la ubicación
/// de la tienda ([storeLatitude], [storeLongitude]), la ruta de la tienda a
/// la entrega; sin ella, la búsqueda del lugar. La entrega es su ubicación
/// ([latitude], [longitude]) si el cliente la guardó; si no, [address] en
/// texto. Una coordenada sin su pareja no cuenta.
Uri mapsLink({
  double? storeLatitude,
  double? storeLongitude,
  required String address,
  double? latitude,
  double? longitude,
}) {
  final destination = _point(latitude, longitude) ?? address;
  return switch (_point(storeLatitude, storeLongitude)) {
    final origin? => Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': origin,
      'destination': destination,
    }),
    null => Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': destination,
    }),
  };
}

String? _point(double? latitude, double? longitude) =>
    latitude == null || longitude == null ? null : '$latitude,$longitude';
