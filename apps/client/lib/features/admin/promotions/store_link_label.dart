import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../banners/store_link.dart';
import '../../../catalog/catalog_providers.dart';

/// A dónde lleva [link], en palabras: "Categoría: Embutidos", "Producto:
/// Jamonada…", "Las promociones", "Búsqueda: queso" o "El catálogo". El
/// nombre de la categoría o del producto sale del catálogo; si no está (o
/// todavía carga), el tipo solo.
String storeLinkDescription(WidgetRef ref, StoreLink link) =>
    switch (link.type) {
      StoreLinkType.category => switch (ref
          .watch(categoriesProvider)
          .value
          ?.where((category) => category.id == link.id)
          .firstOrNull) {
        final category? => 'Categoría: ${category.name}',
        null => 'Una categoría',
      },
      StoreLinkType.product => switch (link.id == null
          ? null
          : ref.watch(productProvider(link.id!)).value) {
        final product? => 'Producto: ${product.name}',
        null => 'Un producto',
      },
      StoreLinkType.promotions => 'Las promociones',
      StoreLinkType.search => 'Búsqueda: ${link.search ?? ''}',
      StoreLinkType.catalog => 'El catálogo',
    };

/// [storeLinkDescription] como texto.
class StoreLinkLabel extends ConsumerWidget {
  const StoreLinkLabel(this.link, {super.key, this.style});

  final StoreLink link;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Text(storeLinkDescription(ref, link), style: style);
}
