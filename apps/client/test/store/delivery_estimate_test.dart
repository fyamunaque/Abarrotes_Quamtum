import 'package:flutter_test/flutter_test.dart';
import 'package:neils/store/delivery_estimate.dart';
import 'package:neils/store/store_settings.dart';

/// La vista previa de la tarifa en Tienda: la base más lo de cada km,
/// redondeado hacia arriba a 10 céntimos, como el estimado del servidor.
void main() {
  StoreSettings rates(int base, int perKm) => StoreSettings(
    name: "Neil's Food Services",
    address: 'Av. Arequipa 1234, Lince',
    deliveryBaseCents: base,
    deliveryPerKmCents: perKm,
  );

  test('base más km, redondeado hacia arriba a 10 céntimos', () {
    // Como en el servidor: 3 049 m con S/ 3.00 + S/ 1.00 por km → S/ 6.10.
    expect(previewDeliveryCents(rates(300, 100), 3.049), 610);
    expect(previewDeliveryCents(rates(300, 130), 3), 690);
  });

  test('a 0 km es la base, también redondeada', () {
    expect(previewDeliveryCents(rates(300, 100), 0), 300);
    expect(previewDeliveryCents(rates(305, 0), 0), 310);
  });

  test('sin errores de coma flotante', () {
    // 2.1 × 100 da 210.00000000000003 en coma flotante.
    expect(previewDeliveryCents(rates(300, 100), 2.1), 510);
  });

  test('sin tarifa, null', () {
    expect(previewDeliveryCents(rates(0, 0), 3), isNull);
  });
}
