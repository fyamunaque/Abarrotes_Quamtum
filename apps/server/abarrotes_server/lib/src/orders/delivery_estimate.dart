import 'dart:math' as math;

/// La tarifa del delivery de la tienda (de `StoreSettings`), lo que hace
/// falta para estimar un envío: la ubicación de la tienda, la base y lo de
/// cada km (en céntimos), el ajuste por calles, la zona habitual y desde
/// cuánto es gratis.
typedef DeliveryRateCard = ({
  double? storeLatitude,
  double? storeLongitude,
  int baseCents,
  int perKmCents,
  int roadFactorPercent,
  int? zoneMeters,
  int? freeFromCents,
});

/// El estimado de un envío: el costo y la distancia (null si no se sabe) y
/// si queda fuera de la zona habitual.
typedef DeliveryEstimate = ({
  int? estimateCents,
  int? distanceMeters,
  bool outsideZone,
});

/// Lo que se responde cuando no se puede estimar.
const DeliveryEstimate unknownDeliveryEstimate = (
  estimateCents: null,
  distanceMeters: null,
  outsideZone: false,
);

/// El estimado del envío a ([latitude], [longitude]) con [rates], para un
/// pedido cuyos productos cuestan [productsCents] (después de promociones y
/// vale):
///
/// 1. la distancia en línea recta ([haversineMeters]) por el ajuste por
///    calles, en metros enteros;
/// 2. la base más lo de cada km, redondeado hacia arriba a 10 céntimos;
/// 3. gratis (0) si [productsCents] llega a `freeFromCents`;
/// 4. fuera de la zona si la distancia pasa `zoneMeters`.
///
/// Sin la ubicación de la tienda o de la dirección, o sin tarifa (base y por
/// km en 0), no se sabe: [unknownDeliveryEstimate]. Es también la sugerencia
/// para el trabajador.
DeliveryEstimate estimateDelivery(
  DeliveryRateCard rates, {
  double? latitude,
  double? longitude,
  required int productsCents,
}) {
  final storeLatitude = rates.storeLatitude;
  final storeLongitude = rates.storeLongitude;
  if (storeLatitude == null ||
      storeLongitude == null ||
      latitude == null ||
      longitude == null ||
      (rates.baseCents == 0 && rates.perKmCents == 0)) {
    return unknownDeliveryEstimate;
  }
  final straight = haversineMeters(
    storeLatitude,
    storeLongitude,
    latitude,
    longitude,
  );
  final meters = (straight * rates.roadFactorPercent / 100).round();
  final free = switch (rates.freeFromCents) {
    final from? => productsCents >= from,
    null => false,
  };
  // En milésimos de céntimo, para redondear sin errores de coma flotante.
  final milli = rates.baseCents * 1000 + meters * rates.perKmCents;
  return (
    estimateCents: free ? 0 : (milli + 9999) ~/ 10000 * 10,
    distanceMeters: meters,
    outsideZone: switch (rates.zoneMeters) {
      final zone? => meters > zone,
      null => false,
    },
  );
}

/// La distancia en línea recta entre dos puntos (grados), en metros
/// redondeados: la fórmula del haversine sobre una esfera de 6 371 km.
int haversineMeters(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final dLatitude = radians(latitude2 - latitude1);
  final dLongitude = radians(longitude2 - longitude1);
  final h =
      math.pow(math.sin(dLatitude / 2), 2) +
      math.cos(radians(latitude1)) *
          math.cos(radians(latitude2)) *
          math.pow(math.sin(dLongitude / 2), 2);
  return (2 * earthRadiusMeters * math.asin(math.sqrt(h))).round();
}
