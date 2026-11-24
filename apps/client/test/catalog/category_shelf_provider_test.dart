import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/catalog/category.dart';
import 'package:neils/catalog/category_shelf_provider.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';

import '../fakes.dart';
import '../support.dart';

/// El estante de una categoría en la portada: sus primeros 12 productos.
void main() {
  const dairy = Category(id: 'cat-lacteos', name: 'Lácteos');
  const bread = Category(id: 'cat-panes', name: 'Panes');

  final products = [
    for (var i = 0; i < 15; i++)
      Product(
        id: 'l$i',
        name: 'Lácteo $i',
        priceCents: 500,
        stock: 10,
        category: dairy,
      ),
    const Product(
      id: 'pan',
      name: 'Pan',
      priceCents: 300,
      stock: 10,
      category: bread,
    ),
  ];

  late FakeCatalogRepository catalog;
  late TestSession session;
  late ProviderContainer container;

  setUp(() {
    catalog = FakeCatalogRepository(
      categoryList: const [dairy, bread],
      productList: products,
    );
    session = TestSession(const SignedOut());
    container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(catalog),
        sessionProvider.overrideWith(() => session),
      ],
    );
    addTearDown(container.dispose);
  });

  test('el estante de una categoría trae sus primeros 12', () async {
    final subscription = container.listen(
      categoryShelfProvider('cat-lacteos'),
      (_, _) {},
    );
    addTearDown(subscription.close);

    final shelf = await container.read(
      categoryShelfProvider('cat-lacteos').future,
    );

    expect(shelf, hasLength(categoryShelfLimit));
    expect(categoryShelfLimit, 12);
    expect(shelf.first.id, 'l0');
    expect(shelf.every((p) => p.category?.id == 'cat-lacteos'), isTrue);
    expect(catalog.requests, [('cat-lacteos', 1)]);
  });

  test('vuelve a pedir si cambia el VIP', () async {
    final subscription = container.listen(
      categoryShelfProvider('cat-panes'),
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(categoryShelfProvider('cat-panes').future);
    expect(catalog.requests, hasLength(1));

    session.set(
      const SignedIn(
        SessionUser(
          id: 'u-1',
          name: 'Ana',
          email: 'ana@tienda.pe',
          role: UserRole.customer,
          isVip: true,
        ),
      ),
    );
    await container.read(categoryShelfProvider('cat-panes').future);

    expect(catalog.requests, [('cat-panes', 1), ('cat-panes', 1)]);
  });
}
