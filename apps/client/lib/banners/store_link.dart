import '../router/routes.dart';

/// A dónde lleva un banner o el aviso de la tienda: siempre un lugar de la
/// tienda (`StoreLinkType` en apps/server).
enum StoreLinkType { category, product, promotions, search, catalog }

/// Un lugar de la tienda: el tipo y, según el tipo, el id (categoría o
/// producto) o el texto de la búsqueda. [route] es su ruta de go_router.
class StoreLink {
  const StoreLink(this.type, {this.id, this.search});

  /// Como lo manda el servidor: `{type, id, search}`.
  factory StoreLink.fromJson(Object? json) => switch (json) {
    {'type': final String name} => switch (StoreLinkType.values
        .asNameMap()[name]) {
      final type? => StoreLink(
        type,
        id: (json as Map)['id'] as String?,
        search: json['search'] as String?,
      ),
      null => throw FormatException('Destino desconocido', name),
    },
    _ => throw FormatException('No es un destino', json),
  };

  final StoreLinkType type;
  final String? id;
  final String? search;

  /// Para el body: solo lo que el tipo lleva.
  Map<String, Object?> toJson() => {
    'type': type.name,
    'id': ?id,
    'search': ?search,
  };

  /// La ruta de la tienda a la que lleva.
  String get route => switch (type) {
    StoreLinkType.category => Routes.catalogOf(id),
    StoreLinkType.product => Routes.product(id ?? ''),
    StoreLinkType.promotions => Routes.promotions,
    StoreLinkType.search => Routes.catalogOf(null, search: search),
    StoreLinkType.catalog => Routes.catalog,
  };

  @override
  bool operator ==(Object other) =>
      other is StoreLink &&
      other.type == type &&
      other.id == id &&
      other.search == search;

  @override
  int get hashCode => Object.hash(type, id, search);

  @override
  String toString() => 'StoreLink(${type.name}, $id, $search)';
}
