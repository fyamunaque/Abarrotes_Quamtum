import 'package:abarrotes_server/src/banners/banners_routes.dart';
import 'package:abarrotes_server/src/banners/banners_service.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:image/image.dart' as img;
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Las imágenes de los banners', (sessionBuilder, _) {
    late Session session;
    late TestClient client;

    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        bannersRoutes(BannersService(now: () => testNow), testGuards(google)),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-admin');
    });

    // Más grandes que lo que se guarda: 3000 × 750 (4:1) y 2160 × 1620 (4:3).
    final desktop = img.encodePng(
      img.Image(width: 3000, height: 750)..clear(img.ColorRgb8(200, 40, 30)),
    );
    final phone = img.encodePng(
      img.Image(width: 2160, height: 1620)..clear(img.ColorRgb8(30, 40, 200)),
    );

    Future<String> create() async {
      final (_, body) = await client.post('/banners', {
        'name': 'Semana del embutido',
        'placement': 'carousel',
        'target': {'type': 'promotions'},
      }, as: 'uid-admin');
      return body['id'] as String;
    }

    Future<ApiResult> upload(String id, String variant, List<int> photo) =>
        client.putBytes(
          '/banners/$id/image/$variant',
          photo,
          as: 'uid-admin',
          contentType: 'image/png',
        );

    Future<(int, int)> sizeOf(String url) async {
      final served = img.decodeJpg((await client.getRaw(url)).bodyBytes)!;
      return (served.width, served.height);
    }

    test('subir la imagen de escritorio y la de teléfono', () async {
      final id = await create();

      final (status, body) = await upload(id, 'desktop', desktop);
      expect(status, 200);
      final desktopUrl = body['desktopImage'] as String;
      expect(desktopUrl, startsWith('/images/banners/$id/'));
      expect(await sizeOf(desktopUrl), (1920, 480));

      final (_, withPhone) = await upload(id, 'phone', phone);
      expect(withPhone['desktopImage'], desktopUrl);
      expect(await sizeOf(withPhone['phoneImage'] as String), (1080, 810));
    });

    test('reemplazar borra la anterior', () async {
      final id = await create();

      final (_, first) = await upload(id, 'desktop', desktop);
      final (_, second) = await upload(id, 'desktop', desktop);

      expect(second['desktopImage'], isNot(first['desktopImage']));
      expect(
        (await client.getRaw(first['desktopImage'] as String)).statusCode,
        404,
      );
      expect(
        (await client.getRaw(second['desktopImage'] as String)).statusCode,
        200,
      );
    });

    test('quitar la de escritorio apaga el banner y volver a subirla no lo '
        'prende', () async {
      final id = await create();
      final (_, uploaded) = await upload(id, 'desktop', desktop);
      await client.patch('/banners/$id', {'active': true}, as: 'uid-admin');

      final (status, removed) = await client.delete(
        '/banners/$id/image/desktop',
        as: 'uid-admin',
      );
      expect(status, 200);
      expect((removed['desktopImage'], removed['active']), (null, false));
      expect(
        (await client.getRaw(uploaded['desktopImage'] as String)).statusCode,
        404,
      );

      final (_, again) = await upload(id, 'desktop', desktop);
      expect(again['active'], isFalse);
    });

    test('quitar la de teléfono deja la de escritorio', () async {
      final id = await create();
      await upload(id, 'desktop', desktop);
      await upload(id, 'phone', phone);
      await client.patch('/banners/$id', {'active': true}, as: 'uid-admin');

      final (_, body) = await client.delete(
        '/banners/$id/image/phone',
        as: 'uid-admin',
      );

      expect(body['phoneImage'], isNull);
      expect(body['desktopImage'], isNotNull);
      expect(body['active'], isTrue);
    });

    test(
      'un archivo que no es imagen o una variante desconocida es 400',
      () async {
        final id = await create();

        final (status, _) = await upload(id, 'desktop', [1, 2, 3, 4]);
        expect(status, 400);
        final (variant, body) = await upload(id, 'tablet', desktop);
        expect((variant, body['message']), (400, 'variant es desktop o phone'));
      },
    );

    test('la imagen se sirve pública y en caché', () async {
      final id = await create();
      final (_, body) = await upload(id, 'desktop', desktop);

      final response = await client.getRaw(body['desktopImage'] as String);

      expect(response.statusCode, 200);
      expect(response.headers['content-type'], startsWith('image/jpeg'));
      expect(
        response.headers['cache-control'],
        'public, max-age=31536000, immutable',
      );
    });

    test('borrar el banner borra sus imágenes', () async {
      final id = await create();
      final (_, a) = await upload(id, 'desktop', desktop);
      final (_, b) = await upload(id, 'phone', phone);

      await client.delete('/banners/$id', as: 'uid-admin');

      expect(
        (await client.getRaw(a['desktopImage'] as String)).statusCode,
        404,
      );
      expect((await client.getRaw(b['phoneImage'] as String)).statusCode, 404);
      expect(await StoreBanner.db.count(session), 0);
    });
  });
}
