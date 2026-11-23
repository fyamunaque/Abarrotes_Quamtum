import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../generated/protocol.dart';
import 'banner_rules.dart';
import 'banners_service.dart';
import 'store_link_targets.dart';

/// Los banners de la portada en el panel (con `promotions.manage`): la
/// lista, crear, editar, ordenar y borrar.
List<RouteEntry> bannersRoutes(BannersService banners, Guards guards) {
  Route manage(Method method, ApiHandler handler) => guards.require(
    Permission.promotionsManage,
    ApiRoute(method, handler),
  );

  Future<Response> withState(
    Session session,
    StoreBanner banner, {
    int status = 200,
  }) async {
    final missing = await banners.missingTargets(session, [banner]);
    return jsonResponse(
      status,
      bannerJson(
        banner,
        now: banners.now,
        targetMissing: missing.contains(banner.id),
      ),
    );
  }

  Future<Map<String, Object?>> listJson(
    Session session,
    List<StoreBanner> list,
  ) async {
    final missing = await banners.missingTargets(session, list);
    return {
      'data': [
        for (final banner in list)
          bannerJson(
            banner,
            now: banners.now,
            targetMissing: missing.contains(banner.id),
          ),
      ],
    };
  }

  return [
    (
      '/banners',
      manage(Method.get, (session, request) async {
        InputReader.query(request, allowed: const {}).check();
        return jsonResponse(
          200,
          await listJson(session, await banners.list(session)),
        );
      }),
    ),
    (
      '/banners',
      // {name, placement, target, startDate?, endDate?}: nace apagado y al
      // final de su lugar.
      manage(Method.post, (session, request) async {
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'name',
            'placement',
            'target',
            'startDate',
            'endDate',
          },
        );
        final name = body.text('name', maxLength: 60);
        final placement = body.oneOf('placement', BannerPlacement.values);
        final target = readStoreLink(body, 'target');
        final startDay = body.day('startDate', required: false);
        final endDay = body.day('endDate', required: false);
        body.check();
        final banner = await banners.create(session, (
          name: name!,
          placement: placement!,
          target: target!,
          startDay: startDay,
          endDay: endDay,
        ), by: request.currentUser);
        return withState(session, banner, status: 201);
      }),
    ),
    (
      '/banners/reorder',
      // {placement, ids}: todos los banners de ese lugar, en el orden nuevo.
      manage(Method.post, (session, request) async {
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'placement', 'ids'},
        );
        final placement = body.oneOf('placement', BannerPlacement.values);
        final ids = body.strings('ids', maxLength: 40, max: 100);
        body.check();
        final parsed = <UuidValue>[];
        for (final id in ids!) {
          try {
            parsed.add(UuidValue.withValidation(id));
          } on FormatException {
            throw const ApiException.badRequest(
              'ids tiene que traer cada banner de ese lugar una vez',
            );
          }
        }
        final ordered = await banners.reorder(
          session,
          placement!,
          parsed,
          by: request.currentUser,
        );
        return jsonResponse(200, await listJson(session, ordered));
      }),
    ),
    (
      '/banners/:id',
      // Campos parciales; null borra una fecha. active: true pide la imagen
      // de escritorio.
      manage(Method.patch, (session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'name',
            'placement',
            'target',
            'startDate',
            'endDate',
            'active',
          },
        );
        final name = body.text('name', maxLength: 60, required: false);
        final placement = body.oneOf(
          'placement',
          BannerPlacement.values,
          required: false,
        );
        final target = readStoreLink(body, 'target', required: false);
        final startDay = body.day(
          'startDate',
          required: false,
          nullable: true,
        );
        final endDay = body.day('endDate', required: false, nullable: true);
        final active = body.boolean('active', required: false);
        body.check();
        final banner = await banners.update(session, id, (
          name: name,
          placement: placement,
          target: target,
          setsStart: body.has('startDate'),
          startDay: startDay,
          setsEnd: body.has('endDate'),
          endDay: endDay,
          active: active,
        ), by: request.currentUser);
        return withState(session, banner);
      }),
    ),
    (
      '/banners/:id',
      manage(Method.delete, (session, request) async {
        await banners.delete(session, idParam(request));
        return Response.noContent();
      }),
    ),
  ];
}

/// Un banner como lo lee el panel: sus días como se escribieron, su estado
/// de hoy y si su destino ya no existe.
Map<String, Object?> bannerJson(
  StoreBanner banner, {
  required DateTime now,
  required bool targetMissing,
}) => {
  'id': banner.id.toString(),
  'name': banner.name,
  'placement': banner.placement.name,
  'desktopImage': banner.desktopImageUrl,
  'phoneImage': banner.phoneImageUrl,
  'target': storeLinkJson(
    banner.targetType,
    banner.targetId,
    banner.targetSearch,
  ),
  'startDate': storedStartDay(banner.startDate),
  'endDate': storedEndDay(banner.endDate),
  'active': banner.active,
  'position': banner.position,
  'status': bannerStatus(banner, now).name,
  'targetMissing': targetMissing,
};
