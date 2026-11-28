import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/money.dart';
import '../common/store_link.dart';
import '../generated/protocol.dart';
import 'store_settings_service.dart';

/// Los datos de la tienda: lectura pública (el cliente los ve al elegir
/// recojo) y edición con `store.manage`.
List<RouteEntry> storeRoutes(StoreSettingsService store, Guards guards) => [
  (
    '/store',
    ApiRoute(Method.get, (session, request) async {
      InputReader.query(request, allowed: const {}).check();
      return jsonResponse(200, storeSettingsJson(await store.get(session)));
    }),
  ),
  (
    '/store',
    // Campos parciales; null borra los opcionales.
    guards.require(
      Permission.storeManage,
      ApiRoute(Method.patch, (session, request) async {
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'name',
            'address',
            'reference',
            'phone',
            'openingHours',
            'pickupInstructions',
            'latitude',
            'longitude',
            'deliveryBase',
            'deliveryPerKm',
            'deliveryRoadFactorPercent',
            'deliveryZoneKm',
            'freeDeliveryFrom',
            'notice',
          },
        );
        final name = body.text('name', maxLength: 100, required: false);
        final address = body.text('address', maxLength: 255, required: false);
        final reference = body.text(
          'reference',
          maxLength: 255,
          nullable: true,
        );
        final phone = body.text('phone', maxLength: 30, nullable: true);
        final openingHours = body.text(
          'openingHours',
          maxLength: 500,
          nullable: true,
        );
        final pickupInstructions = body.text(
          'pickupInstructions',
          maxLength: 500,
          nullable: true,
        );
        // La ubicación de la tienda: las dos juntas; null las quita.
        final latitude = body.decimal(
          'latitude',
          min: -90,
          max: 90,
          nullable: true,
        );
        final longitude = body.decimal(
          'longitude',
          min: -180,
          max: 180,
          nullable: true,
        );
        if (body.has('latitude') != body.has('longitude') ||
            (latitude == null) != (longitude == null)) {
          body.reject('latitude y longitude van juntas');
        }
        // La tarifa del delivery (en soles; se guarda en céntimos y metros).
        final deliveryBase = body.cents(
          'deliveryBase',
          minCents: 0,
          maxCents: 10000,
          required: false,
        );
        final deliveryPerKm = body.cents(
          'deliveryPerKm',
          minCents: 0,
          maxCents: 5000,
          required: false,
        );
        final roadFactor = body.integer(
          'deliveryRoadFactorPercent',
          min: 100,
          max: 300,
          required: false,
        );
        final zoneKm = body.decimal(
          'deliveryZoneKm',
          min: 0.5,
          max: 50,
          required: false,
          nullable: true,
        );
        final freeFrom = body.cents(
          'freeDeliveryFrom',
          minCents: 0,
          required: false,
          nullable: true,
        );
        // El aviso de arriba: {text (1–120), target?}; null lo quita.
        final notice = body.object(
          'notice',
          allowed: const {'text', 'target'},
          required: false,
          nullable: true,
        );
        final noticeText = notice?.text('text', maxLength: 120);
        final noticeTarget = notice == null
            ? null
            : readStoreLink(
                notice,
                'target',
                label: 'notice.target',
                required: false,
                nullable: true,
              );
        body.check();

        final saved = await store.update(session, (current) {
          var settings = current.copyWith(name: name, address: address);
          if (body.has('reference')) {
            settings = settings.copyWith(reference: reference);
          }
          if (body.has('phone')) settings = settings.copyWith(phone: phone);
          if (body.has('openingHours')) {
            settings = settings.copyWith(openingHours: openingHours);
          }
          if (body.has('latitude')) {
            settings = settings.copyWith(
              latitude: latitude,
              longitude: longitude,
            );
          }
          if (body.has('pickupInstructions')) {
            settings = settings.copyWith(
              pickupInstructions: pickupInstructions,
            );
          }
          settings = settings.copyWith(
            deliveryBaseCents: deliveryBase,
            deliveryPerKmCents: deliveryPerKm,
            deliveryRoadFactorPercent: roadFactor,
          );
          if (body.has('deliveryZoneKm')) {
            settings = settings.copyWith(
              deliveryZoneMeters: zoneKm == null
                  ? null
                  : (zoneKm * 1000).round(),
            );
          }
          if (body.has('freeDeliveryFrom')) {
            settings = settings.copyWith(freeDeliveryFromCents: freeFrom);
          }
          if (body.has('notice')) {
            settings = settings.copyWith(
              noticeText: noticeText,
              noticeTargetType: noticeTarget?.type,
              noticeTargetId: noticeTarget?.id,
              noticeTargetSearch: noticeTarget?.search,
            );
          }
          return settings;
        }, by: request.currentUser);
        return jsonResponse(200, storeSettingsJson(saved));
      }),
    ),
  ),
];

/// Los datos de la tienda como los lee la app. `updatedAt` va en null
/// mientras nadie los cargó.
Map<String, Object?> storeSettingsJson(StoreSettings settings) => {
  'name': settings.name,
  'address': settings.address,
  'reference': settings.reference,
  'phone': settings.phone,
  'openingHours': settings.openingHours,
  'pickupInstructions': settings.pickupInstructions,
  'latitude': settings.latitude,
  'longitude': settings.longitude,
  // La tarifa del delivery: montos en texto, la zona en km.
  'deliveryBase': formatMoney(settings.deliveryBaseCents),
  'deliveryPerKm': formatMoney(settings.deliveryPerKmCents),
  'deliveryRoadFactorPercent': settings.deliveryRoadFactorPercent,
  'deliveryZoneKm': switch (settings.deliveryZoneMeters) {
    final meters? => meters / 1000,
    null => null,
  },
  'freeDeliveryFrom': switch (settings.freeDeliveryFromCents) {
    final cents? => formatMoney(cents),
    null => null,
  },
  // El aviso de arriba de la tienda, o null sin texto.
  'notice': switch (settings.noticeText) {
    final text? => {
      'text': text,
      'target': switch (settings.noticeTargetType) {
        final type? => storeLinkJson(
          type,
          settings.noticeTargetId,
          settings.noticeTargetSearch,
        ),
        null => null,
      },
    },
    null => null,
  },
  'updatedAt': settings.id == null
      ? null
      : settings.updatedAt.toUtc().toIso8601String(),
};
