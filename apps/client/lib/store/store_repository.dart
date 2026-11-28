import '../common/api_client.dart';
import 'store_settings.dart';

/// Los datos de la tienda. Los errores salen como `ApiFailure`.
abstract interface class StoreRepository {
  /// `GET /store`: público, sin cuenta.
  Future<StoreSettings> settings();

  /// `PATCH /store` (con `store.manage`): guarda [settings] y devuelve
  /// cómo quedaron. Los campos opcionales en null se borran.
  Future<StoreSettings> update(StoreSettings settings);
}

class HttpStoreRepository implements StoreRepository {
  HttpStoreRepository(this._api, this._authed);

  final ApiClient _api;
  final AuthedApi _authed;

  @override
  Future<StoreSettings> update(StoreSettings settings) async {
    final json = await _authed.patch('/store', {
      'name': settings.name,
      'address': settings.address,
      'reference': settings.reference,
      'phone': settings.phone,
      'openingHours': settings.openingHours,
      'pickupInstructions': settings.pickupInstructions,
      'latitude': settings.latitude,
      'longitude': settings.longitude,
      // Los montos en soles; null quita la zona y el envío gratis.
      'deliveryBase': settings.deliveryBaseCents / 100,
      'deliveryPerKm': settings.deliveryPerKmCents / 100,
      'deliveryRoadFactorPercent': settings.deliveryRoadFactorPercent,
      'deliveryZoneKm': settings.deliveryZoneKm,
      'freeDeliveryFrom': switch (settings.freeDeliveryFromCents) {
        final cents? => cents / 100,
        null => null,
      },
      // El aviso de arriba; null lo quita.
      'notice': switch (settings.notice) {
        final notice? => {
          'text': notice.text,
          'target': notice.target?.toJson(),
        },
        null => null,
      },
    }, fallback: 'No se pudieron guardar los datos de la tienda.');
    return decodeResponse(() => StoreSettings.fromJson(json));
  }

  @override
  Future<StoreSettings> settings() async {
    final json = await _api.get(
      '/store',
      fallback: 'No se pudieron cargar los datos de la tienda.',
    );
    return decodeResponse(() => StoreSettings.fromJson(json));
  }
}
