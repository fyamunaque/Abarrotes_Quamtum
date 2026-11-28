import 'package:abarrotes_server/src/banners/banners_routes.dart';
import 'package:abarrotes_server/src/banners/banners_service.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/products/catalog_link_targets.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Los banners de la tienda', (sessionBuilder, _) {
    late Session session;
    late TestClient client;
    late Category embutidos;
    late Product jamonada;

    // testNow cae el 1 de octubre de 2026 en Lima.
    setUp(() async {
      session = sessionBuilder.build();
      final server = await serveRoutes(
        () => session,
        bannersRoutes(
          BannersService(
            targets: const CatalogLinkTargets(),
            now: () => testNow,
          ),
          testGuards(google),
        ),
      );
      client = TestClient(server, google);
      addTearDown(server.close);
      await insertStaff(session, 'uid-admin');
      embutidos = await Category.db.insertRow(
        session,
        Category(name: 'Embutidos'),
      );
      jamonada = await Product.db.insertRow(
        session,
        Product(
          name: 'Jamonada especial Suiza',
          sku: '3580',
          priceCents: 1320,
          categoryId: embutidos.id!,
          currentStock: 40,
        ),
      );
    });

    /// Un banner prendido con su imagen de escritorio (escrita directo en
    /// la base: las subidas tienen su propio test).
    Future<StoreBanner> live(
      String name, {
      BannerPlacement placement = BannerPlacement.carousel,
      StoreLinkType type = StoreLinkType.promotions,
      UuidValue? targetId,
      int position = 0,
      bool active = true,
      bool withImage = true,
      DateTime? startDate,
      DateTime? endDate,
    }) => StoreBanner.db.insertRow(
      session,
      StoreBanner(
        name: name,
        placement: placement,
        targetType: type,
        targetId: targetId,
        position: position,
        active: active,
        desktopImageUrl: withImage ? '/images/banners/x/$name.jpg' : null,
        startDate: startDate,
        endDate: endDate,
      ),
    );

    Future<List<String>> activeNames() async {
      final (status, body) = await client.get('/banners/active');
      expect(status, 200);
      return [
        for (final banner in (body['data'] as List).cast<Map>())
          banner['name'] as String,
      ];
    }

    test('solo los vigentes, con imagen y en orden', () async {
      await live('Segundo', position: 1);
      await live('Primero');
      await live('Intermedio', placement: BannerPlacement.middle);
      await live('Apagado', active: false, position: 2);
      await live('Sin imagen', withImage: false, position: 3);
      await live(
        'Programado',
        position: 4,
        startDate: DateTime.utc(2026, 10, 5, 5),
      );
      await live(
        'Terminado',
        position: 5,
        endDate: DateTime.utc(2026, 10, 1, 5),
      );

      expect(await activeNames(), ['Primero', 'Segundo', 'Intermedio']);
      final (_, body) = await client.get('/banners/active');
      expect((body['data'] as List).first, {
        'id': isA<String>(),
        'name': 'Primero',
        'placement': 'carousel',
        'desktopImage': '/images/banners/x/Primero.jpg',
        'phoneImage': null,
        'target': {'type': 'promotions', 'id': null, 'search': null},
      });
    });

    test(
      'un banner cuyo producto se dio de baja no sale y el panel lo marca',
      () async {
        await live(
          'Jamonada',
          type: StoreLinkType.product,
          targetId: jamonada.id,
        );
        expect(await activeNames(), ['Jamonada']);

        await Product.db.updateRow(session, jamonada.copyWith(active: false));

        expect(await activeNames(), isEmpty);
        final (_, panel) = await client.get('/banners', as: 'uid-admin');
        expect(
          ((panel['data'] as List).single as Map)['targetMissing'],
          isTrue,
        );
      },
    );

    test('la categoría borrada, igual', () async {
      final otra = await Category.db.insertRow(
        session,
        Category(name: 'Panes'),
      );
      await live('Panes', type: StoreLinkType.category, targetId: otra.id);
      await live(
        'Embutidos',
        type: StoreLinkType.category,
        targetId: embutidos.id,
        position: 1,
      );

      await Category.db.deleteRow(session, otra);

      expect(await activeNames(), ['Embutidos']);
    });

    test('sin cuenta', () async {
      await live('Primero');

      final (status, _) = await client.get('/banners/active');

      expect(status, 200);
    });
  });
}
