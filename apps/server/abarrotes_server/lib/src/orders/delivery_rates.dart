import 'package:serverpod/serverpod.dart';

import 'delivery_estimate.dart';

/// De dónde sacan los pedidos la tarifa del delivery: la implementa el
/// dominio `store` (`StoreDeliveryRates`), así `orders` no importa su
/// lógica.
abstract interface class DeliveryRates {
  /// La tarifa vigente (dentro de [transaction], si la hay).
  Future<DeliveryRateCard> current(
    Session session, {
    Transaction? transaction,
  });
}

/// Sin tarifa ni ubicación de la tienda: nunca hay estimado.
const DeliveryRateCard noDeliveryRates = (
  storeLatitude: null,
  storeLongitude: null,
  baseCents: 0,
  perKmCents: 0,
  roadFactorPercent: 130,
  zoneMeters: null,
  freeFromCents: null,
);

/// [DeliveryRates] sin tarifa (los tests que no la usan).
class NoDeliveryRates implements DeliveryRates {
  const NoDeliveryRates();

  @override
  Future<DeliveryRateCard> current(
    Session session, {
    Transaction? transaction,
  }) async => noDeliveryRates;
}
