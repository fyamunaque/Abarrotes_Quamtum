import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Si los lugares a los que lleva un banner todavía existen: las categorías
/// que no se borraron y los productos activos. Lo implementa `products`
/// (`CatalogLinkTargets`) y llega a los banners por constructor, así este
/// dominio no importa la lógica del catálogo.
abstract interface class StoreLinkTargets {
  /// De [ids] (categorías o productos, según [type]), los que existen. Para
  /// los demás tipos (sin id), vacío.
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  );
}

/// Sin catálogo (los tests que no lo usan): todo existe.
class NoStoreLinkTargets implements StoreLinkTargets {
  const NoStoreLinkTargets();

  @override
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  ) async => switch (type) {
    StoreLinkType.category || StoreLinkType.product => ids,
    _ => const {},
  };
}
