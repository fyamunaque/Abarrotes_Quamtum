import '../banners/store_link.dart';
import '../common/money.dart';

/// El aviso de arriba de la tienda: el texto y, si tiene, a dónde lleva.
typedef StoreNotice = ({String text, StoreLink? target});

/// Los datos de la tienda, como los manda `GET /store` (apps/server): dónde
/// y cuándo se recogen los pedidos, dónde está y su tarifa de delivery.
class StoreSettings {
  const StoreSettings({
    required this.name,
    required this.address,
    this.reference,
    this.phone,
    this.openingHours,
    this.pickupInstructions,
    this.latitude,
    this.longitude,
    this.deliveryBaseCents = 0,
    this.deliveryPerKmCents = 0,
    this.deliveryRoadFactorPercent = 130,
    this.deliveryZoneKm,
    this.freeDeliveryFromCents,
    this.notice,
  });

  factory StoreSettings.fromJson(Object? json) => switch (json) {
    {'name': final String name, 'address': final String address} &&
        final Map<Object?, Object?> map =>
      StoreSettings(
        name: name,
        address: address,
        reference: map['reference'] as String?,
        phone: map['phone'] as String?,
        openingHours: map['openingHours'] as String?,
        pickupInstructions: map['pickupInstructions'] as String?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        // Sin los campos (un servidor anterior), sin tarifa.
        deliveryBaseCents: switch (map['deliveryBase']) {
          final String amount => parseCents(amount),
          _ => 0,
        },
        deliveryPerKmCents: switch (map['deliveryPerKm']) {
          final String amount => parseCents(amount),
          _ => 0,
        },
        deliveryRoadFactorPercent:
            map['deliveryRoadFactorPercent'] as int? ?? 130,
        deliveryZoneKm: (map['deliveryZoneKm'] as num?)?.toDouble(),
        freeDeliveryFromCents: switch (map['freeDeliveryFrom']) {
          final String amount => parseCents(amount),
          _ => null,
        },
        // Sin el campo (un servidor anterior), sin aviso.
        notice: switch (map['notice']) {
          {'text': final String text} && final Map<Object?, Object?> notice => (
            text: text,
            target: switch (notice['target']) {
              null => null,
              final target => StoreLink.fromJson(target),
            },
          ),
          _ => null,
        },
      ),
    _ => throw FormatException('No son los datos de la tienda', json),
  };

  final String name;

  /// Vacía mientras la tienda no la cargó.
  final String address;

  /// Cómo llegar ("frente al parque").
  final String? reference;
  final String? phone;

  /// El horario de atención, en texto.
  final String? openingHours;

  /// Qué hacer al llegar a recoger un pedido.
  final String? pickupInstructions;

  /// Dónde está la tienda: el origen de "Ver en Maps". Van las dos o
  /// ninguna.
  final double? latitude;
  final double? longitude;

  /// La tarifa del delivery: la base y lo que suma cada km (en céntimos). En
  /// 0 las dos, no hay tarifa y el carrito dice que la tienda calcula el
  /// envío.
  final int deliveryBaseCents;
  final int deliveryPerKmCents;

  /// El ajuste por calles: 130 cuenta 1 km en línea recta como 1.3.
  final int deliveryRoadFactorPercent;

  /// La zona habitual, en km; null sin zona.
  final double? deliveryZoneKm;

  /// Desde este monto, el estimado es gratis; null nunca.
  final int? freeDeliveryFromCents;

  /// El aviso de arriba de la tienda, o null.
  final StoreNotice? notice;
}
