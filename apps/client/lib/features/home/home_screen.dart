import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../banners/banner_providers.dart';
import '../../banners/store_banner.dart';
import '../../catalog/catalog_providers.dart';
import '../../catalog/category_shelf_provider.dart';
import '../../catalog/product.dart';
import '../../offers/offer.dart';
import '../../offers/offers_providers.dart';
import '../../router/routes.dart';
import '../../session/session.dart';
import '../../session/session_provider.dart';
import '../offers/exclusive_offers.dart';
import '../shared/account.dart';
import '../shared/brand.dart';
import '../shared/lazy_reveal.dart';
import '../shared/store_search_field.dart';
import 'banner_carousel.dart';
import 'brand_banner.dart';
import 'category_circles.dart';
import 'product_shelf.dart';
import 'store_footer.dart';

/// Inicio, como las tiendas mayoristas: arriba, de borde a borde, el
/// carrusel de banners (sin banners, el de la marca); en el teléfono, el
/// buscador encima. Después "Compra por categorías", los estantes ("Tu
/// reposición habitual" con cuenta, "Promociones de la semana", el banner
/// intermedio, "Lo más pedido" y uno por categoría, pedidos recién al
/// bajar), las ofertas exclusivas de un VIP y el pie. Deslizar hacia abajo
/// vuelve a pedir el perfil, los banners, las categorías, los estantes y las
/// ofertas.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= AccountActions.wideFrom;
    final signedIn = ref.watch(
      sessionProvider.select((session) => session is SignedIn),
    );
    final banners = ref.watch(activeBannersProvider).value ?? const [];
    List<StoreBanner> placed(BannerPlacement placement) => [
      for (final banner in banners)
        if (banner.placement == placement) banner,
    ];
    final gap = wide ? 32.0 : 24.0;
    final frequent = signedIn ? ref.watch(frequentProductsProvider) : null;
    final promotions = _promotions(ref);
    final suggested = ref.watch(suggestedProductsProvider);
    // Un producto en dos estantes: la foto que viaja al detalle es la del de
    // más arriba.
    final abovePromotions = _idsOf(frequent);
    final aboveSuggested = {...abovePromotions, ..._idsOf(promotions)};
    final aboveCategories = {...aboveSuggested, ..._idsOf(suggested)};

    return PublicScaffold(
      maxWidth: 1120,
      onRefresh: () async {
        await ref.read(sessionProvider.notifier).refreshProfile();
        ref
          ..invalidate(activeBannersProvider)
          ..invalidate(exclusiveOffersProvider)
          ..invalidate(categoriesProvider)
          ..invalidate(onSalePageProvider)
          ..invalidate(frequentProductsProvider)
          ..invalidate(suggestedProductsProvider)
          ..invalidate(categoryShelfProvider);
      },
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!wide)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: StoreSearchField(),
            ),
          BannerCarousel(
            banners: placed(BannerPlacement.carousel),
            compact: !wide,
            fallback: BrandBanner(compact: !wide),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: wide ? 16 : 8),
          const CategoryCircles(),
          if (frequent != null)
            _Shelf(
              title: 'Tu reposición habitual',
              products: frequent,
              seeAllRoute: Routes.catalog,
              gap: gap,
            ),
          _Shelf(
            title: 'Promociones de la semana',
            products: promotions,
            seeAllRoute: Routes.promotions,
            seeAllLabel: 'Ver todas',
            withoutHero: abovePromotions,
            gap: gap,
          ),
          if (placed(BannerPlacement.middle) case final middle
              when middle.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: BannerCarousel(
                banners: middle,
                compact: !wide,
                fallback: const SizedBox.shrink(),
              ),
            ),
          _Shelf(
            title: 'Lo más pedido',
            products: suggested,
            seeAllRoute: Routes.catalog,
            seeAllLabel: 'Ver catálogo',
            withoutHero: aboveSuggested,
            gap: gap,
          ),
          for (final category
              in ref.watch(categoriesProvider).value ?? const [])
            LazyReveal(
              key: ValueKey('shelf-${category.id}'),
              placeholderHeight: wide ? 420 : 380,
              builder: (_) => Consumer(
                builder: (context, ref, _) => _Shelf(
                  title: category.name,
                  products: ref.watch(categoryShelfProvider(category.id)),
                  seeAllRoute: Routes.catalogOf(category.id),
                  gap: gap,
                  withoutHero: aboveCategories,
                ),
              ),
            ),
          const ExclusiveOffers(),
          if (wide) ...[const SizedBox(height: 16), const StoreFooter()],
        ],
      ),
    );
  }

  /// Los productos que muestra un estante.
  static Set<String> _idsOf(AsyncValue<List<Product>>? products) => {
    for (final product in (products?.value ?? const <Product>[]).take(
      ProductShelf.maxProducts,
    ))
      product.id,
  };

  /// Las promociones de hoy, sin las que un VIP ya ve en sus ofertas
  /// exclusivas.
  static AsyncValue<List<Product>> _promotions(WidgetRef ref) {
    final exclusive = {
      for (final offer
          in ref.watch(exclusiveOffersProvider).value ?? const <Offer>[])
        offer.productId,
    };
    return ref
        .watch(onSaleProductsProvider)
        .whenData(
          (products) => [
            for (final product in products)
              if (!exclusive.contains(product.id)) product,
          ],
        );
  }
}

/// Un estante con su espacio debajo; vacío o con error, nada (ni el
/// espacio).
class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.title,
    required this.products,
    required this.seeAllRoute,
    required this.gap,
    this.seeAllLabel = 'Ver todo',
    this.withoutHero = const {},
  });

  final String title;
  final AsyncValue<List<Product>> products;
  final String seeAllRoute;
  final String seeAllLabel;
  final double gap;
  final Set<String> withoutHero;

  @override
  Widget build(BuildContext context) {
    final hidden = switch (products) {
      AsyncValue(value: final list?) => list.isEmpty,
      AsyncValue(hasError: true) => true,
      _ => false,
    };
    if (hidden) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: ProductShelf(
        title: title,
        products: products,
        seeAllRoute: seeAllRoute,
        seeAllLabel: seeAllLabel,
        withoutHero: withoutHero,
      ),
    );
  }
}
