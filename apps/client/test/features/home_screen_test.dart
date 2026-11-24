import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/app.dart';
import 'package:neils/banners/banner_providers.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/catalog/category.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/features/home/banner_carousel.dart';
import 'package:neils/features/home/brand_banner.dart';
import 'package:neils/features/home/category_circles.dart';
import 'package:neils/features/home/product_shelf.dart';
import 'package:neils/features/home/store_footer.dart';
import 'package:neils/features/shared/brand.dart';
import 'package:neils/features/shared/store_search_field.dart';
import 'package:neils/offers/offer.dart';
import 'package:neils/offers/offers_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';

import '../fakes.dart';
import '../support.dart';

/// La portada: el carrusel de borde a borde, las categorías en círculos y
/// los estantes.
void main() {
  useBundledFonts();

  const embutidos = Category(id: 'cat-embutidos', name: 'Embutidos');
  const panes = Category(id: 'cat-panes', name: 'Panes');
  const salsas = Category(id: 'cat-salsas', name: 'Salsas');
  const ham = Product(
    id: 'jamonada',
    name: 'Jamonada especial',
    priceCents: 1290,
    promoPriceCents: 990,
    stock: 30,
    category: embutidos,
  );
  const bun = Product(
    id: 'pan',
    name: 'Pan de hamburguesa',
    priceCents: 650,
    stock: 30,
    category: panes,
  );

  StoreBanner banner(String id, BannerPlacement placement) => StoreBanner(
    id: id,
    name: 'Banner $id',
    placement: placement,
    desktopImageUrl: '/images/banners/$id/desktop.jpg',
    phoneImageUrl: '/images/banners/$id/phone.jpg',
    target: const StoreLink(StoreLinkType.promotions),
  );

  late TestSession session;
  late FakeCatalogRepository catalog;
  late FakeOffersRepository offers;
  late FakeBannerRepository banners;

  setUp(() {
    catalog = FakeCatalogRepository(
      categoryList: const [groceries, dairy],
      productList: const [rice, oil, milk],
      frequentList: const [milk],
      suggestedList: const [rice, milk],
    );
    offers = FakeOffersRepository();
    banners = FakeBannerRepository([
      banner('arriba', BannerPlacement.carousel),
      banner('medio', BannerPlacement.middle),
    ]);
  });

  /// La app entera en la portada, con el router.
  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    Session signedIn = const SignedOut(),
    Size size = const Size(1280, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    session = TestSession(signedIn);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(() => session),
          catalogRepositoryProvider.overrideWithValue(catalog),
          offersRepositoryProvider.overrideWithValue(offers),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
          bannerRepositoryProvider.overrideWithValue(banners),
        ],
        child: const NeilsApp(),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NeilsApp)),
    );
    final router = container.read(routerProvider)..go('/');
    await tester.pumpAndSettle();
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  /// El alto de arriba de [finder] en la pantalla.
  double top(WidgetTester tester, Finder finder) =>
      tester.getRect(finder.first).top;

  Finder carousel(BannerPlacement placement) => find.byWidgetPredicate(
    (w) =>
        w is BannerCarousel &&
        w.banners.isNotEmpty &&
        w.banners.first.placement == placement,
  );

  /// La lista vertical de la pantalla (no la fila de un estante).
  Finder page() => find.byWidgetPredicate(
    (w) => w is SingleChildScrollView && w.scrollDirection == Axis.vertical,
  );

  testWidgets('el logo va en la barra', (tester) async {
    await pumpApp(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(NeilsLogo),
      ),
      findsOneWidget,
    );
  });

  testWidgets('escritorio: carrusel, categorías y estantes en orden', (
    tester,
  ) async {
    await pumpApp(tester);

    // El carrusel va de borde a borde, arriba de todo.
    final top0 = tester.getRect(carousel(BannerPlacement.carousel));
    expect(top0.left, 0);
    expect(top0.width, 1280);
    final order = [
      top(tester, carousel(BannerPlacement.carousel)),
      top(tester, find.text('Compra por categorías')),
      top(tester, find.text('Promociones de la semana')),
      top(tester, carousel(BannerPlacement.middle)),
      top(tester, find.text('Lo más pedido')),
    ];
    expect(order, [...order]..sort());
    // Sin cuenta, no hay reposición habitual.
    expect(find.text('Tu reposición habitual'), findsNothing);
    // Lo de antes se fue.
    expect(find.text('Promociones para tu negocio'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('sin banners, el de la marca', (tester) async {
    banners.banners = [];
    final router = await pumpApp(tester);

    expect(find.byType(BrandBanner), findsOneWidget);
    expect(tester.getRect(find.byType(BrandBanner)).width, 1280);
    // Sin intermedio: no ocupa lugar.
    expect(carousel(BannerPlacement.middle), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Ver catálogo'));
    await tester.pumpAndSettle();
    expect(location(router), '/catalogo');
  });

  testWidgets('si los banners fallan, el de la marca', (tester) async {
    banners.failure = const ApiFailure('Sin red', status: 500);
    await pumpApp(tester);

    expect(find.byType(BrandBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con cuenta, tu reposición habitual primero', (tester) async {
    await pumpApp(tester, signedIn: signedInAs(UserRole.customer));

    expect(
      top(tester, find.text('Tu reposición habitual')),
      lessThan(top(tester, find.text('Promociones de la semana'))),
    );
    expect(
      top(tester, find.text('Compra por categorías')),
      lessThan(top(tester, find.text('Tu reposición habitual'))),
    );
  });

  testWidgets('cada estante lleva a su lista', (tester) async {
    final router = await pumpApp(tester);

    Finder seeAll(String title, String label) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byType(ProductShelf),
      ),
      matching: find.text(label),
    );
    await tester.ensureVisible(seeAll('Promociones de la semana', 'Ver todas'));
    await tester.tap(seeAll('Promociones de la semana', 'Ver todas'));
    await tester.pumpAndSettle();
    expect(location(router), '/catalogo?promos=1');

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(seeAll('Lo más pedido', 'Ver catálogo'));
    await tester.tap(seeAll('Lo más pedido', 'Ver catálogo'));
    await tester.pumpAndSettle();
    expect(location(router), '/catalogo');
  });

  testWidgets('el banner intermedio entre promociones y lo más pedido', (
    tester,
  ) async {
    await pumpApp(tester);

    final middle = tester.getRect(carousel(BannerPlacement.middle));
    expect(
      middle.top,
      greaterThan(top(tester, find.text('Promociones de la semana'))),
    );
    expect(middle.bottom, lessThan(top(tester, find.text('Lo más pedido'))));
    // En el ancho del contenido, no de borde a borde.
    expect(middle.width, lessThanOrEqualTo(1120));
  });

  testWidgets('los estantes de categoría se piden al bajar', (tester) async {
    catalog = FakeCatalogRepository(
      categoryList: const [groceries, dairy, embutidos, panes, salsas],
      productList: const [rice, oil, milk, ham, bun],
      suggestedList: const [rice, milk],
    );
    await pumpApp(tester, size: const Size(1280, 800));

    List<String> categoryRequests() => [
      for (final (category, _) in catalog.requests) ?category,
    ];
    // Al abrir, ninguna categoría (están lejos).
    expect(categoryRequests(), isEmpty);

    await tester.drag(page(), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(categoryRequests(), contains('cat-abarrotes'));
    expect(categoryRequests(), isNot(contains('cat-salsas')));

    await tester.drag(page(), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(categoryRequests(), contains('cat-salsas'));
    // Cada estante, una vez.
    expect(
      categoryRequests().where((id) => id == 'cat-abarrotes'),
      hasLength(1),
    );
    // Con su nombre de título y "Ver todo" a su catálogo.
    expect(find.text('Embutidos'), findsWidgets);
  });

  testWidgets('teléfono: buscador, carrusel y estantes que se deslizan', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: const Size(390, 844),
      signedIn: signedInAs(UserRole.customer),
    );

    expect(
      top(tester, find.byType(StoreSearchField)),
      lessThan(top(tester, carousel(BannerPlacement.carousel))),
    );
    final slides = tester.getRect(carousel(BannerPlacement.carousel));
    expect(slides.width, 390);
    // El saludo se fue.
    expect(find.textContaining('Buen'), findsNothing);
    // Los estantes, en tarjetas que se deslizan.
    expect(find.byType(ProductShelf), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('VIP: sus ofertas exclusivas', (tester) async {
    offers = FakeOffersRepository(const [
      Offer(
        id: 'o-1',
        productId: 'aceite',
        productName: 'Aceite vegetal 1 L',
        priceCents: 1090,
        promoPriceCents: 790,
        endDate: '2026-10-31',
        vip: true,
      ),
    ]);
    final customer = signedInAs(UserRole.customer);
    await pumpApp(
      tester,
      signedIn: SignedIn(customer.user.copyWith(isVip: true)),
    );

    expect(find.text('Ofertas exclusivas'), findsOneWidget);
    // El aceite es su única promoción y ya está en sus ofertas: el estante
    // de promociones no la repite (y sin otra, no ocupa lugar).
    expect(find.text('Promociones de la semana'), findsNothing);
  });

  testWidgets('deslizar hacia abajo vuelve a pedir', (tester) async {
    await pumpApp(tester, signedIn: signedInAs(UserRole.customer));
    final before = (
      catalog.frequentCalls,
      catalog.suggestedCalls,
      catalog.onSaleRequests.length,
      banners.calls,
    );

    await tester.fling(page(), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(session.refreshes, 1);
    expect(catalog.frequentCalls, before.$1 + 1);
    expect(catalog.suggestedCalls, before.$2 + 1);
    expect(catalog.onSaleRequests.length, greaterThan(before.$3));
    expect(banners.calls, before.$4 + 1);
  });

  testWidgets('el pie muestra la dirección de la tienda', (tester) async {
    await pumpApp(tester);

    final footer = find.byType(StoreFooter);
    await tester.ensureVisible(footer);
    expect(
      find.descendant(
        of: footer,
        matching: find.text('Av. Arequipa 1234, Lince'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('las categorías en círculos llevan a su catálogo', (
    tester,
  ) async {
    final router = await pumpApp(tester);

    expect(find.byType(CategoryCircles), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(CategoryCircles),
        matching: find.text('Lácteos'),
      ),
    );
    await tester.pumpAndSettle();
    expect(location(router), '/catalogo?categoria=cat-lacteos');
  });

  testWidgets('oscuro, 320 px y texto al 130 % sin desbordes', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [Size(320, 700), Size(1280, 900)]) {
      await pumpApp(
        tester,
        size: size,
        signedIn: signedInAs(UserRole.customer),
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
