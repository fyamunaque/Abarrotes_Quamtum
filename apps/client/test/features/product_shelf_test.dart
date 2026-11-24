import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/cart/cart.dart';
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/features/catalog/product_card.dart';
import 'package:neils/features/home/product_shelf.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/theme/neils_theme.dart';

import '../support.dart';

/// Los estantes de la portada: la barra roja con su título y "Ver todo", y
/// las tarjetas en una fila que se desliza.
void main() {
  useBundledFonts();

  List<Product> products(int count) => [
    for (var i = 0; i < count; i++)
      Product(
        id: 'p$i',
        name: 'Producto $i',
        priceCents: 1000 + i * 100,
        stock: 20,
      ),
  ];

  Future<void> pump(
    WidgetTester tester,
    AsyncValue<List<Product>> value, {
    Size size = const Size(1280, 900),
    bool dark = false,
    double textScale = 1,
    Set<String> withoutHero = const {},
    String title = 'Lo más pedido',
    String seeAllLabel = 'Ver todo',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ProductShelf(
                  title: title,
                  seeAllLabel: seeAllLabel,
                  products: value,
                  seeAllRoute: '/catalogo',
                  withoutHero: withoutHero,
                ),
              ],
            ),
          ),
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
          sessionProvider.overrideWith(() => TestSession(const SignedOut())),
          cartStorageProvider.overrideWithValue(
            MemoryCartStorage(const Cart()),
          ),
        ],
        child: MaterialApp.router(
          theme: neilsTheme(),
          darkTheme: neilsTheme(Brightness.dark),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder card(String id) => find.byKey(ValueKey(id), skipOffstage: false);

  /// Si la tarjeta [id] se ve entera dentro de la pantalla.
  bool fullyShown(WidgetTester tester, String id) {
    final rect = tester.getRect(card(id));
    final width = tester.view.physicalSize.width;
    return rect.left >= 0 && rect.right <= width;
  }

  testWidgets('el estante: título, ver todo y sus tarjetas', (tester) async {
    await pump(tester, AsyncData(products(3)));

    expect(find.text('Lo más pedido'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(3));
    await tester.tap(find.text('Producto 1'));
    await tester.pumpAndSettle();
    expect(find.text('Llegó a /producto/p1'), findsOneWidget);
  });

  testWidgets('"Ver todo" abre su lista', (tester) async {
    await pump(tester, AsyncData(products(3)));

    await tester.tap(find.text('Ver todo'));
    await tester.pumpAndSettle();
    expect(find.text('Llegó a /catalogo'), findsOneWidget);
  });

  testWidgets('hasta 12', (tester) async {
    await pump(tester, AsyncData(products(15)));

    expect(
      find.byType(ProductCard, skipOffstage: false),
      findsNWidgets(ProductShelf.maxProducts),
    );
    expect(ProductShelf.maxProducts, 12);
    expect(card('p12'), findsNothing);
  });

  testWidgets('vacío o con error no ocupa lugar', (tester) async {
    await pump(tester, const AsyncData([]));
    expect(find.text('Lo más pedido'), findsNothing);
    expect(
      tester.getSize(find.byType(ProductShelf, skipOffstage: false)).height,
      0,
    );

    await pump(tester, AsyncError(Exception('sin red'), StackTrace.empty));
    expect(find.text('Lo más pedido'), findsNothing);
    expect(
      tester.getSize(find.byType(ProductShelf, skipOffstage: false)).height,
      0,
    );
  });

  testWidgets('cargando, tarjetas grises', (tester) async {
    await pump(tester, const AsyncLoading());

    expect(find.text('Lo más pedido'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(ValueKey('shelf-loading-$i')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('shelf-loading-4')), findsNothing);
    expect(find.byType(ProductCard), findsNothing);
  });

  testWidgets('las flechas pasan de página', (tester) async {
    await pump(tester, AsyncData(products(12)));

    expect(fullyShown(tester, 'p0'), isTrue);
    expect(fullyShown(tester, 'p11'), isFalse);
    expect(find.byTooltip('Anteriores'), findsNothing);
    expect(find.byKey(const ValueKey('shelf-dot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('shelf-dot-2')), findsOneWidget);

    await tester.tap(find.byTooltip('Siguientes'));
    await tester.pumpAndSettle();
    expect(fullyShown(tester, 'p0'), isFalse);
    expect(fullyShown(tester, 'p5'), isTrue);

    await tester.tap(find.byTooltip('Siguientes'));
    await tester.pumpAndSettle();
    expect(fullyShown(tester, 'p11'), isTrue);
    expect(find.byTooltip('Siguientes'), findsNothing);

    await tester.tap(find.byTooltip('Anteriores'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Anteriores'));
    await tester.pumpAndSettle();
    expect(fullyShown(tester, 'p0'), isTrue);
  });

  testWidgets('las tarjetas no bajan de 168 px', (tester) async {
    for (final size in const [
      Size(1280, 900),
      Size(900, 900),
      Size(390, 844),
    ]) {
      await pump(tester, AsyncData(products(12)), size: size);
      expect(
        tester.getSize(card('p0')).width,
        greaterThanOrEqualTo(ProductShelf.minCardWidth),
        reason: '$size',
      );
    }
    expect(ProductShelf.minCardWidth, 168);
  });

  testWidgets('en el teléfono se desliza y la siguiente asoma', (tester) async {
    await pump(tester, AsyncData(products(6)), size: const Size(390, 844));

    expect(find.byTooltip('Siguientes'), findsNothing);
    // La segunda (o la tercera) se ve cortada: invita a deslizar.
    final second = tester.getRect(card('p1'));
    final third = tester.getRect(card('p2'));
    expect(
      second.right > 390 || (third.left < 390 && third.right > 390),
      isTrue,
    );

    await tester.fling(card('p0'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(tester.getRect(card('p0')).right, lessThan(16));
  });

  testWidgets('sin Hero los que ya se ven más arriba', (tester) async {
    await pump(tester, AsyncData(products(3)), withoutHero: {'p1'});

    Finder heroOf(String id) =>
        find.descendant(of: card(id), matching: find.byType(Hero));
    expect(heroOf('p0'), findsOneWidget);
    expect(heroOf('p1'), findsNothing);
    expect(heroOf('p2'), findsOneWidget);
  });

  testWidgets('en el teléfono la fila llega al borde de la pantalla', (
    tester,
  ) async {
    // Por fuera del margen de 16: así se ve la tarjeta que sigue.
    await pump(tester, AsyncData(products(6)), size: const Size(390, 844));
    SingleChildScrollView row() => tester.widget<SingleChildScrollView>(
      find
          .ancestor(
            of: card('p0'),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    expect(row().clipBehavior, Clip.none);

    // En escritorio, dentro del ancho del contenido.
    await pump(tester, AsyncData(products(6)));
    expect(row().clipBehavior, Clip.hardEdge);
  });

  testWidgets('en el teléfono, el título en una línea', (tester) async {
    // El más largo de la portada, con su botón.
    await pump(
      tester,
      AsyncData(products(3)),
      size: const Size(390, 844),
      title: 'Promociones de la semana',
      seeAllLabel: 'Ver todas',
    );

    expect(
      tester.getSize(find.text('Promociones de la semana')).height,
      lessThan(30),
    );
  });

  testWidgets('oscuro, 320 px y texto al 130 % sin desbordes', (tester) async {
    await pump(
      tester,
      AsyncData(products(6)),
      size: const Size(320, 700),
      dark: true,
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Lo más pedido'), findsOneWidget);
    expect(find.text('Ver todo'), findsOneWidget);
  });
}
