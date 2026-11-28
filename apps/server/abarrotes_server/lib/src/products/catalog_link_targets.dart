import 'package:serverpod/serverpod.dart';

import '../banners/store_link_targets.dart';
import '../generated/protocol.dart';

/// [StoreLinkTargets] con el catálogo: las categorías que existen y los
/// productos activos (uno dado de baja ya no es un destino). Se inyecta en
/// los banners desde `server.dart`.
class CatalogLinkTargets implements StoreLinkTargets {
  const CatalogLinkTargets();

  @override
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  ) async {
    if (ids.isEmpty) return const {};
    return switch (type) {
      StoreLinkType.category => {
        for (final category in await Category.db.find(
          session,
          where: (category) => category.id.inSet(ids),
        ))
          category.id!,
      },
      StoreLinkType.product => {
        for (final product in await Product.db.find(
          session,
          where: (product) =>
              product.id.inSet(ids) & product.active.equals(true),
        ))
          product.id!,
      },
      _ => const {},
    };
  }
}
