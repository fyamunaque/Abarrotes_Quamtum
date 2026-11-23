import 'package:flutter_test/flutter_test.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/router/routes.dart';

/// A dónde lleva un banner o el aviso: siempre una ruta de la tienda.
void main() {
  test('cada destino lleva a su ruta', () {
    expect(
      const StoreLink(StoreLinkType.category, id: 'cat-1').route,
      Routes.catalogOf('cat-1'),
    );
    expect(
      const StoreLink(StoreLinkType.product, id: 'p 1').route,
      Routes.product('p 1'),
    );
    expect(const StoreLink(StoreLinkType.promotions).route, Routes.promotions);
    expect(
      const StoreLink(StoreLinkType.search, search: 'queso fresco').route,
      Routes.catalogOf(null, search: 'queso fresco'),
    );
    expect(const StoreLink(StoreLinkType.catalog).route, Routes.catalog);
  });

  test('de ida y vuelta, como lo manda el servidor', () {
    final link = StoreLink.fromJson({
      'type': 'category',
      'id': 'cat-1',
      'search': null,
    });

    expect(link, const StoreLink(StoreLinkType.category, id: 'cat-1'));
    expect(link.toJson(), {'type': 'category', 'id': 'cat-1'});
    expect(const StoreLink(StoreLinkType.search, search: 'queso').toJson(), {
      'type': 'search',
      'search': 'queso',
    });
    expect(() => StoreLink.fromJson({'type': 'tablet'}), throwsFormatException);
  });
}
