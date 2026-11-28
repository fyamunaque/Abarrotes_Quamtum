import 'store_settings.dart';

/// Lo que costaría un envío de [km] (por calles) con la tarifa de
/// [settings]: la base más lo de cada km, redondeado hacia arriba a 10
/// céntimos, como el estimado del servidor (`orders/delivery_estimate.dart`).
/// Null sin tarifa (base y por km en 0). Para la vista previa de Tienda.
int? previewDeliveryCents(StoreSettings settings, double km) {
  if (settings.deliveryBaseCents == 0 && settings.deliveryPerKmCents == 0) {
    return null;
  }
  // En metros y milésimos de céntimo: sin errores de coma flotante.
  final meters = (km * 1000).round();
  final milli =
      settings.deliveryBaseCents * 1000 + meters * settings.deliveryPerKmCents;
  return (milli + 9999) ~/ 10000 * 10;
}
