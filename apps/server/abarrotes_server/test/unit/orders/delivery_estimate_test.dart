import 'package:abarrotes_server/src/orders/delivery_estimate.dart';
import 'package:test/test.dart';

/// El estimado del envío: la distancia en línea recta por el ajuste por
/// calles, la base más lo de cada km redondeado hacia arriba a 10 céntimos,
/// gratis desde un monto y la zona habitual.
void main() {
  /// La tienda en Lince, con S/ 3.00 de base y S/ 1.00 por km.
  const rates = (
    storeLatitude: -12.087,
    storeLongitude: -77.039,
    baseCents: 300,
    perKmCents: 100,
    roadFactorPercent: 130,
    zoneMeters: null,
    freeFromCents: null,
  );

  /// 2 345 m al norte de la tienda, en línea recta.
  const north = (latitude: -12.065910908341205, longitude: -77.039);

  DeliveryEstimate estimate(
    DeliveryRateCard rates, {
    ({double latitude, double longitude})? at = north,
    int productsCents = 5000,
  }) => estimateDelivery(
    rates,
    latitude: at?.latitude,
    longitude: at?.longitude,
    productsCents: productsCents,
  );

  test('base más km, redondeado hacia arriba a 10 céntimos', () {
    // 2 345 m × 130 % = 3 049 m; 300 + 304.9 = 604.9 → 610.
    expect(estimate(rates), (
      estimateCents: 610,
      distanceMeters: 3049,
      outsideZone: false,
    ));
  });

  test('el mismo punto es la base', () {
    expect(
      estimate(rates, at: (latitude: -12.087, longitude: -77.039)),
      (estimateCents: 300, distanceMeters: 0, outsideZone: false),
    );
    // Una base que no cae en 10 céntimos también sube.
    expect(
      estimate(
        (
          storeLatitude: -12.087,
          storeLongitude: -77.039,
          baseCents: 305,
          perKmCents: 0,
          roadFactorPercent: 130,
          zoneMeters: null,
          freeFromCents: null,
        ),
        at: (latitude: -12.087, longitude: -77.039),
      ).estimateCents,
      310,
    );
  });

  test('gratis desde el monto exacto', () {
    final free = (
      storeLatitude: -12.087,
      storeLongitude: -77.039,
      baseCents: 300,
      perKmCents: 100,
      roadFactorPercent: 130,
      zoneMeters: null,
      freeFromCents: 15000,
    );

    expect(estimate(free, productsCents: 15000), (
      estimateCents: 0,
      distanceMeters: 3049,
      outsideZone: false,
    ));
    expect(estimate(free, productsCents: 14999).estimateCents, 610);
  });

  test('fuera de la zona', () {
    DeliveryRateCard zone(int meters) => (
      storeLatitude: -12.087,
      storeLongitude: -77.039,
      baseCents: 300,
      perKmCents: 100,
      roadFactorPercent: 130,
      zoneMeters: meters,
      freeFromCents: null,
    );

    expect(estimate(zone(3000)), (
      estimateCents: 610,
      distanceMeters: 3049,
      outsideZone: true,
    ));
    // Justo en el borde, adentro.
    expect(estimate(zone(3049)).outsideZone, isFalse);
  });

  test('sin ubicación o sin tarifa, null', () {
    const unknown = (
      estimateCents: null,
      distanceMeters: null,
      outsideZone: false,
    );
    // Sin la ubicación de la dirección.
    expect(estimate(rates, at: null), unknown);
    // Sin la de la tienda.
    expect(
      estimate((
        storeLatitude: null,
        storeLongitude: null,
        baseCents: 300,
        perKmCents: 100,
        roadFactorPercent: 130,
        zoneMeters: 1000,
        freeFromCents: null,
      )),
      unknown,
    );
    // Sin tarifa (base y por km en 0).
    expect(
      estimate((
        storeLatitude: -12.087,
        storeLongitude: -77.039,
        baseCents: 0,
        perKmCents: 0,
        roadFactorPercent: 130,
        zoneMeters: 1000,
        freeFromCents: null,
      )),
      unknown,
    );
  });

  test('haversineMeters entre dos puntos de Lima', () {
    // De la Plaza de Armas al Parque Kennedy: unos 8.4 km en línea recta.
    expect(
      haversineMeters(-12.0464, -77.0428, -12.1211, -77.0297),
      closeTo(8427.5, 5),
    );
    expect(haversineMeters(-12.087, -77.039, -12.087, -77.039), 0);
  });
}
