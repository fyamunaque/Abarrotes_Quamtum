import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_provider.dart';
import 'catalog_providers.dart';
import 'product.dart';

/// Cuántos productos lleva el estante de una categoría.
const categoryShelfLimit = 12;

/// El estante de una categoría en la portada: los primeros
/// [categoryShelfLimit] de la primera página del catálogo de esa categoría,
/// con el precio de la cuenta (vuelve a pedirlos si cambia el VIP). La
/// portada lo pide recién cuando el estante está por verse.
final categoryShelfProvider = FutureProvider.autoDispose
    .family<List<Product>, String>((ref, categoryId) async {
      ref.watch(isVipProvider);
      final page = await ref
          .watch(catalogRepositoryProvider)
          .products(categoryId: categoryId);
      return page.items.take(categoryShelfLimit).toList();
    });
