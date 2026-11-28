import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/catalog/category.dart';
import 'package:neils/features/home/category_circles.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/theme/neils_theme.dart';

import '../fakes.dart';
import '../support.dart';

/// "Compra por categorías": un círculo por categoría.
void main() {
  useBundledFonts();

  const dairy = Category(
    id: 'cat-lacteos',
    name: 'Lácteos',
    imageUrl: '/images/categories/lacteos.jpg',
  );
  const bread = Category(id: 'cat-panes', name: 'Panes');
  const sauces = Category(id: 'cat-salsas', name: 'Salsas y condimentos');

  List<Category> many(int count) => [
    for (var i = 0; i < count; i++) Category(id: 'c$i', name: 'Categoría $i'),
  ];

  Future<void> pump(
    WidgetTester tester, {
    List<Category> categories = const [dairy, bread, sauces],
    Size size = const Size(1280, 900),
    FakeCatalogRepository? catalog,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [CategoryCircles(), Text('Debajo')],
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/catalogo',
          builder: (_, state) => Text('Llegó a ${state.uri}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(
            catalog ?? FakeCatalogRepository(categoryList: categories),
          ),
        ],
        child: MaterialApp.router(theme: neilsTheme(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder circle(String id) => find.byKey(ValueKey('category-$id'));

  testWidgets('un círculo por categoría y lleva a su catálogo', (tester) async {
    await pump(tester);

    expect(find.text('Compra por categorías'), findsOneWidget);
    for (final name in ['Lácteos', 'Panes', 'Salsas y condimentos']) {
      expect(find.text(name), findsOneWidget);
    }
    // En escritorio, círculos de 88 px.
    expect(
      tester.getSize(
        find.descendant(
          of: circle('cat-lacteos'),
          matching: find.byType(ClipOval),
        ),
      ),
      const Size(88, 88),
    );
    await tester.tap(find.text('Lácteos'));
    await tester.pumpAndSettle();
    expect(
      find.text('Llegó a ${Routes.catalogOf('cat-lacteos')}'),
      findsOneWidget,
    );
  });

  testWidgets('"Ver todas" abre el catálogo', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Ver todas'));
    await tester.pumpAndSettle();
    expect(find.text('Llegó a /catalogo'), findsOneWidget);
  });

  testWidgets('sin foto, la inicial', (tester) async {
    await pump(tester);

    expect(
      find.descendant(of: circle('cat-panes'), matching: find.text('P')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: circle('cat-panes'), matching: find.byType(Image)),
      findsNothing,
    );
    // Con foto, la pide (en los tests no carga y queda la inicial).
    final photo = tester.widget<Image>(
      find.descendant(of: circle('cat-lacteos'), matching: find.byType(Image)),
    );
    expect(
      (photo.image as NetworkImage).url,
      endsWith('/images/categories/lacteos.jpg'),
    );
  });

  testWidgets('en escritorio, flechas solo si no entran', (tester) async {
    await pump(tester);
    expect(find.byTooltip('Más categorías'), findsNothing);

    await pump(tester, categories: many(20));
    expect(find.byTooltip('Categorías anteriores'), findsNothing);
    final before = tester.getRect(circle('c0')).left;
    await tester.tap(find.byTooltip('Más categorías'));
    await tester.pumpAndSettle();
    expect(tester.getRect(circle('c0')).left, lessThan(before));
    expect(find.byTooltip('Categorías anteriores'), findsOneWidget);
  });

  testWidgets('en el teléfono se desliza', (tester) async {
    await pump(tester, categories: many(10), size: const Size(390, 844));

    expect(find.byTooltip('Más categorías'), findsNothing);
    expect(
      tester.getSize(
        find.descendant(of: circle('c0'), matching: find.byType(ClipOval)),
      ),
      const Size(64, 64),
    );
    await tester.fling(circle('c0'), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(tester.getRect(circle('c0')).right, lessThan(16));
  });

  testWidgets('en el teléfono, el título en una línea y la fila al borde', (
    tester,
  ) async {
    await pump(tester, categories: many(10), size: const Size(390, 844));

    expect(
      tester.getSize(find.text('Compra por categorías')).height,
      lessThan(30),
    );
    final row = tester.widget<SingleChildScrollView>(
      find
          .ancestor(
            of: circle('c0'),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    expect(row.clipBehavior, Clip.none);
  });

  testWidgets('el nombre va en dos líneas como máximo', (tester) async {
    await pump(
      tester,
      categories: const [
        Category(
          id: 'largo',
          name: 'Abarrotes, conservas, menestras y productos de despensa',
        ),
      ],
    );

    final text = tester.widget<Text>(
      find.descendant(of: circle('largo'), matching: find.byType(Text)).last,
    );
    expect(text.maxLines, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mientras cargan o si fallan, no ocupan lugar', (tester) async {
    await pump(tester, categories: const []);
    expect(find.text('Compra por categorías'), findsNothing);
    expect(tester.getSize(find.byType(CategoryCircles)).height, 0);
  });
}
