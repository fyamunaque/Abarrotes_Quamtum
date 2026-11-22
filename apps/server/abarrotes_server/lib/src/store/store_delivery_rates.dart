import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../orders/delivery_estimate.dart';
import '../orders/delivery_rates.dart';
import 'store_settings_service.dart';

/// La tarifa del delivery de los datos de la tienda, para los pedidos
/// (`orders` la recibe como [DeliveryRates]). Mientras nadie cargó los
/// datos, la de [StoreSettingsService.defaults]: sin tarifa.
class StoreDeliveryRates implements DeliveryRates {
  const StoreDeliveryRates();

  @override
  Future<DeliveryRateCard> current(
    Session session, {
    Transaction? transaction,
  }) async {
    final settings =
        await StoreSettings.db.findFirstRow(
          session,
          transaction: transaction,
        ) ??
        StoreSettingsService.defaults;
    return (
      storeLatitude: settings.latitude,
      storeLongitude: settings.longitude,
      baseCents: settings.deliveryBaseCents,
      perKmCents: settings.deliveryPerKmCents,
      roadFactorPercent: settings.deliveryRoadFactorPercent,
      zoneMeters: settings.deliveryZoneMeters,
      freeFromCents: settings.freeDeliveryFromCents,
    );
  }
}
