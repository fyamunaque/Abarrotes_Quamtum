import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/photos.dart';
import '../common/store_link.dart';
import '../generated/protocol.dart';
import 'banner_images.dart';
import 'banner_rules.dart';
import 'banners_service.dart';

/// Los banners de la portada: en el panel (con `promotions.manage`), la
/// lista, crear, editar, ordenar, sus imágenes y borrar; para la tienda (sin
/// cuenta), los vigentes y sus imágenes.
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

  BannerVariant variantOf(Request request) =>
      BannerVariant.values.asNameMap()[request.rawPathParameters[#variant]] ??
      (throw const ApiException.badRequest('variant es desktop o phone'));

  return [
    (
      '/banners/active',
      // Pública: los que la tienda muestra hoy, en orden.
      ApiRoute(Method.get, (session, request) async {
        InputReader.query(request, allowed: const {}).check();
        return jsonResponse(200, {
          'data': [
            for (final banner in await banners.active(session))
              bannerPublicJson(banner),
          ],
        });
      }),
    ),
    (
      '${BannerImages.urlPrefix}:bannerId/:file',
      // Pública, como las fotos de categorías. Cada imagen subida tiene un
      // nombre nuevo: el navegador la guarda en caché para siempre.
      ApiRoute(Method.get, (session, request) async {
        final image = await banners.image(
          session,
          request.rawPathParameters[#bannerId] ?? '',
          request.rawPathParameters[#file] ?? '',
        );
        if (image == null) {
          throw const ApiException(404, 'Imagen no encontrada');
        }
        return Response.ok(
          body: Body.fromData(image, mimeType: MimeType.parse('image/jpeg')),
          headers: Headers.build((headers) {
            headers['Cache-Control'] = const [
              'public, max-age=31536000, immutable',
            ];
          }),
        );
      }),
    ),
    (
      '/banners/:id/image/:variant',
      // La imagen (desktop o phone), tal cual (sin JSON): JPEG, PNG o WebP.
      // Se guarda procesada y reemplaza a la que tenía.
      manage(Method.put, (session, request) async {
        final id = idParam(request);
        final variant = variantOf(request);
        final jpeg = banners.processImage(
          await readPhotoBody(request),
          variant,
        );
        final banner = await banners.setImage(
          session,
          id,
          variant,
          jpeg,
          by: request.currentUser,
        );
        return withState(session, banner);
      }),
    ),
    (
      '/banners/:id/image/:variant',
      // Sin la de escritorio, queda apagado.
      manage(Method.delete, (session, request) async {
        final banner = await banners.removeImage(
          session,
          idParam(request),
          variantOf(request),
          by: request.currentUser,
        );
        return withState(session, banner);
      }),
    ),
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
      // {name, placement, target, startDate?, endDate?, desktopImage?,
      // phoneImage?}: nace apagado y al final de su lugar.
      manage(Method.post, (session, request) async {
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'name',
            'placement',
            'target',
            'startDate',
            'endDate',
            ..._imageFields,
          },
        );
        final name = body.text('name', maxLength: 60);
        final placement = body.oneOf('placement', BannerPlacement.values);
        final target = readStoreLink(body, 'target');
        final startDay = body.day('startDate', required: false);
        final endDay = body.day('endDate', required: false);
        final (:desktop, :phone) = _readImageUrls(body);
        body.check();
        final banner = await banners.create(session, (
          name: name!,
          placement: placement!,
          target: target!,
          startDay: startDay,
          endDay: endDay,
          desktopImageUrl: desktop,
          phoneImageUrl: phone,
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
      // de escritorio (vale la URL que llega en el mismo body).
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
            ..._imageFields,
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
        final (:desktop, :phone) = _readImageUrls(body);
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
          desktopImageUrl: desktop,
          phoneImageUrl: phone,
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

/// Las URL de las imágenes en el body de crear y editar.
const _imageFields = {'desktopImage', 'phoneImage'};

/// `desktopImage` y `phoneImage` (opcionales): una URL http(s) externa de
/// hasta 2000 caracteres, sin espacios alrededor. La imagen la sirve otro
/// sitio; las subidas van por PUT /banners/:id/image/:variant, y quitar una,
/// por DELETE.
({String? desktop, String? phone}) _readImageUrls(InputReader body) => (
  desktop: body.url('desktopImage', maxLength: 2000, required: false),
  phone: body.url('phoneImage', maxLength: 2000, required: false),
);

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

/// Un banner como lo lee la tienda: sin su estado ni sus días.
Map<String, Object?> bannerPublicJson(StoreBanner banner) => {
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
};
