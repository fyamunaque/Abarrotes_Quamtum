import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/features/home/banner_carousel.dart';
import 'package:neils/features/home/brand_banner.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/theme/neils_theme.dart';

import '../fakes.dart';
import '../support.dart';

/// La portada: el carrusel de banners de arriba (y, sin banners, el de la
/// marca).
void main() {
  useBundledFonts();

  StoreBanner banner(
    String id,
    String name, {
    StoreLink target = const StoreLink(StoreLinkType.catalog),
    bool phone = false,
  }) => StoreBanner(
    id: id,
    name: name,
    placement: BannerPlacement.carousel,
    desktopImageUrl: '/images/banners/$id/desktop.jpg',
    phoneImageUrl: phone ? '/images/banners/$id/phone.jpg' : null,
    target: target,
  );

  final three = [
    banner(
      'b1',
      'Ofertas de la semana',
      target: const StoreLink(StoreLinkType.promotions),
    ),
    banner(
      'b2',
      'Lácteos frescos',
      target: const StoreLink(StoreLinkType.category, id: 'cat-lacteos'),
    ),
    banner(
      'b3',
      'Hot dog Suiza',
      target: const StoreLink(StoreLinkType.product, id: 'hotdog'),
    ),
  ];

  const fallback = Text('El de la marca');

  /// El carrusel en la portada de una app con rutas, en [size]. Las otras
  /// rutas dicen dónde se llegó.
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1280, 900),
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (reduceMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: ListView(children: [child])),
        ),
        GoRoute(
          path: '/catalogo',
          builder: (_, state) => Text('Llegó a ${state.uri}'),
        ),
        GoRoute(
          path: '/producto/:id',
          builder: (_, state) => Text('Llegó a ${state.uri}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: MaterialApp.router(theme: neilsTheme(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// El banner [name] (su botón, con su nombre para el lector de pantalla).
  Finder shown(String name) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == name &&
        widget.properties.button == true,
  );

  /// El banner que se ve entero.
  String visible(WidgetTester tester) {
    final frame = tester.getRect(find.byType(BannerCarousel));
    final names = [
      for (final b in three)
        if (shown(b.name).evaluate().isNotEmpty &&
            frame.contains(tester.getRect(shown(b.name)).center) &&
            tester.getRect(shown(b.name)).left >= frame.left - 1)
          b.name,
    ];
    expect(names, hasLength(1), reason: 'se ve más de uno: $names');
    return names.single;
  }

  /// La URL de la imagen del banner que se ve.
  String imageUrl(WidgetTester tester) {
    final images = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as NetworkImage).url)
        .toList();
    return images.single;
  }

  testWidgets('avanza solo cada 6 segundos', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    expect(visible(tester), 'Ofertas de la semana');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
    await tester.pump(BannerCarousel.interval);
    await tester.pumpAndSettle();
    expect(visible(tester), 'Hot dog Suiza');
    // Después del último, vuelve al primero.
    await tester.pump(BannerCarousel.interval);
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
  });

  testWidgets('se detiene con el puntero encima', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(BannerCarousel)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 13));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');

    // Al salir, vuelve a contar desde cero.
    await mouse.moveTo(const Offset(5, 880));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
  });

  testWidgets('se detiene mientras el dedo lo toca', (tester) async {
    await pump(
      tester,
      BannerCarousel(banners: three, fallback: fallback, compact: true),
      size: const Size(390, 844),
    );

    final finger = await tester.startGesture(
      tester.getCenter(find.byType(BannerCarousel)),
    );
    await tester.pump(const Duration(seconds: 13));
    expect(visible(tester), 'Ofertas de la semana');
    // Un arrastre corto (no un toque): vuelve a su lugar.
    await finger.moveBy(const Offset(-30, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
    // Al soltar, vuelve a contar.
    await tester.pump(BannerCarousel.interval);
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
  });

  testWidgets('no avanza con reducir el movimiento', (tester) async {
    await pump(
      tester,
      BannerCarousel(banners: three, fallback: fallback),
      reduceMotion: true,
    );

    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
    // Las flechas sí, sin animar.
    await tester.tap(find.byTooltip('Banner siguiente'));
    await tester.pump();
    expect(visible(tester), 'Lácteos frescos');
  });

  testWidgets('flechas y puntitos en escritorio', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    expect(find.byKey(const ValueKey('banner-dot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('banner-dot-2')), findsOneWidget);
    await tester.tap(find.byTooltip('Banner siguiente'));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
    await tester.tap(find.byTooltip('Banner anterior'));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Ofertas de la semana');
    // Del primero, "anterior" va al último.
    await tester.tap(find.byTooltip('Banner anterior'));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Hot dog Suiza');
  });

  testWidgets('se desliza en el teléfono', (tester) async {
    await pump(
      tester,
      BannerCarousel(banners: three, fallback: fallback, compact: true),
      size: const Size(390, 844),
    );

    expect(find.byTooltip('Banner siguiente'), findsNothing);
    expect(find.byKey(const ValueKey('banner-dot-1')), findsOneWidget);
    await tester.fling(
      find.byType(BannerCarousel),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
  });

  testWidgets('el teléfono usa su imagen o la de escritorio', (tester) async {
    final mixed = [
      banner('b1', 'Ofertas de la semana', phone: true),
      banner('b2', 'Lácteos frescos'),
    ];
    await pump(
      tester,
      BannerCarousel(banners: mixed, fallback: fallback, compact: true),
      size: const Size(390, 844),
    );

    // Con alguna imagen de teléfono, el marco es 4:3.
    expect(tester.getSize(find.byType(PageView)), const Size(390, 292.5));
    expect(imageUrl(tester), endsWith('/images/banners/b1/phone.jpg'));
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(imageUrl(tester), endsWith('/images/banners/b2/desktop.jpg'));
  });

  testWidgets('sin imágenes de teléfono, el teléfono va en 4:1', (
    tester,
  ) async {
    await pump(
      tester,
      BannerCarousel(banners: three, fallback: fallback, compact: true),
      size: const Size(390, 844),
    );

    expect(tester.getSize(find.byType(PageView)), const Size(390, 97.5));
    expect(imageUrl(tester), endsWith('/images/banners/b1/desktop.jpg'));
  });

  testWidgets('en escritorio, de borde a borde en 4:1', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    expect(tester.getSize(find.byType(PageView)), const Size(1280, 320));
    expect(imageUrl(tester), endsWith('/images/banners/b1/desktop.jpg'));
  });

  testWidgets('tocar un banner lleva a su destino', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    await tester.tap(shown('Ofertas de la semana'));
    await tester.pumpAndSettle();
    expect(find.text('Llegó a /catalogo?promos=1'), findsOneWidget);
  });

  testWidgets('tocar el de un producto lleva al producto', (tester) async {
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    await tester.tap(find.byTooltip('Banner anterior'));
    await tester.pumpAndSettle();
    await tester.tap(shown('Hot dog Suiza'));
    await tester.pumpAndSettle();
    expect(find.text('Llegó a /producto/hotdog'), findsOneWidget);
  });

  testWidgets('uno solo, sin flechas ni avance', (tester) async {
    await pump(
      tester,
      BannerCarousel(banners: [three.first], fallback: fallback),
    );

    expect(find.byTooltip('Banner siguiente'), findsNothing);
    expect(find.byTooltip('Banner anterior'), findsNothing);
    expect(find.byKey(const ValueKey('banner-dot-0')), findsNothing);
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(shown('Ofertas de la semana'), findsOneWidget);
  });

  testWidgets('sin banners, el de la marca', (tester) async {
    await pump(tester, const BannerCarousel(banners: [], fallback: fallback));

    expect(find.text('El de la marca'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('una URL de otro sitio se ve aunque no permita CORS', (
    tester,
  ) async {
    const cdn = 'https://cdn.pe/embutidos.jpg';
    await pump(
      tester,
      const BannerCarousel(
        banners: [
          StoreBanner(
            id: 'b1',
            name: 'Semana del embutido',
            placement: BannerPlacement.carousel,
            desktopImageUrl: cdn,
            target: StoreLink(StoreLinkType.promotions),
          ),
        ],
        fallback: fallback,
      ),
    );

    // En la web, si el sitio no deja descargarla, va en un <img>.
    final image = tester.widget<Image>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is NetworkImage &&
            (widget.image as NetworkImage).url == cdn,
      ),
    );
    expect(
      (image.image as NetworkImage).webHtmlElementStrategy,
      WebHtmlElementStrategy.fallback,
    );
  });

  testWidgets('una imagen que no carga no lo rompe', (tester) async {
    // En los tests ninguna imagen de red carga: el marco queda y las flechas
    // siguen.
    await pump(tester, BannerCarousel(banners: three, fallback: fallback));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PageView)), const Size(1280, 320));
    await tester.tap(find.byTooltip('Banner siguiente'));
    await tester.pumpAndSettle();
    expect(visible(tester), 'Lácteos frescos');
    await tester.pump(BannerCarousel.interval);
    await tester.pumpAndSettle();
    expect(visible(tester), 'Hot dog Suiza');
  });

  group('BrandBanner', () {
    testWidgets('el titular, el horario y "Ver catálogo"', (tester) async {
      await pump(tester, const BrandBanner());

      expect(
        find.text('Insumos para restaurantes y cafeterías', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Atendemos Lun a sáb de 8 a 20 h'), findsOneWidget);
      await tester.tap(find.text('Ver catálogo'));
      await tester.pumpAndSettle();
      expect(find.text('Llegó a /catalogo'), findsOneWidget);
    });

    testWidgets('en el mismo marco que los banners', (tester) async {
      await pump(tester, const BrandBanner());
      expect(tester.getSize(find.byType(BrandBanner)), const Size(1280, 320));

      await pump(
        tester,
        const BrandBanner(compact: true),
        size: const Size(390, 844),
      );
      expect(tester.getSize(find.byType(BrandBanner)), const Size(390, 292.5));
    });

    testWidgets('en una ventana angosta de escritorio no se desborda', (
      tester,
    ) async {
      await pump(tester, const BrandBanner(), size: const Size(840, 700));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(BrandBanner)), const Size(840, 210));
    });
  });
}
