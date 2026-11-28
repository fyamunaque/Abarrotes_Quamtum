/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A dónde lleva un banner o el aviso de la tienda: siempre un lugar de la
/// tienda, nunca un enlace escrito a mano.
enum StoreLinkType implements _isc.SerializableModel {
  /// El catálogo de una categoría (con su id).
  category,

  /// El detalle de un producto (con su id).
  product,

  /// Los productos en promoción.
  promotions,

  /// El catálogo con una búsqueda (con su texto).
  search,

  /// El catálogo completo.
  catalog;

  static StoreLinkType fromJson(String name) {
    switch (name) {
      case 'category':
        return StoreLinkType.category;
      case 'product':
        return StoreLinkType.product;
      case 'promotions':
        return StoreLinkType.promotions;
      case 'search':
        return StoreLinkType.search;
      case 'catalog':
        return StoreLinkType.catalog;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "StoreLinkType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
