import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../catalog/product.dart';

import '../features/account/my_account_screen.dart';
import '../features/admin/admin_home_screen.dart';
import '../features/admin/admin_shell.dart';
import '../features/admin/categories/admin_categories_screen.dart';
import '../features/admin/inventory/admin_inventory_screen.dart';
import '../features/admin/no_access_screen.dart';
import '../features/admin/orders/admin_orders_screen.dart';
import '../features/admin/orders/admin_pickup_screen.dart';
import '../features/admin/products/admin_products_screen.dart';
import '../features/admin/promotions/admin_banners_screen.dart';
import '../features/admin/promotions/admin_promo_codes_screen.dart';
import '../features/admin/promotions/admin_promotions_screen.dart';
import '../features/admin/store/admin_store_screen.dart';
import '../features/admin/team/admin_roles_screen.dart';
import '../features/admin/team/admin_team_screen.dart';
import '../features/admin/vip/admin_vip_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/catalog/product_detail_screen.dart';
import '../features/home/home_screen.dart';
import '../features/orders/my_orders_screen.dart';
import '../features/addresses/my_addresses_screen.dart';
import '../features/rewards/my_rewards_screen.dart';
import '../features/admin/rewards/admin_deliver_voucher_screen.dart';
import '../features/admin/rewards/admin_reward_customers_screen.dart';
import '../features/admin/rewards/admin_reward_items_screen.dart';
import '../features/admin/rewards/admin_reward_rules_screen.dart';
import '../features/admin/rewards/admin_reward_settings_screen.dart';
import '../features/admin/rewards/admin_rewards_summary_screen.dart';
import '../features/shared/not_found_screen.dart';
import '../features/showcase/showcase_screen.dart';
import '../session/session_provider.dart';
import 'navigation.dart';
import 'route_guard.dart';
import 'routes.dart';

/// El router de la app. No se reconstruye cuando cambia la sesión: la escucha
/// y vuelve a evaluar el guard sobre la ruta actual (refreshListenable).
final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => sessionChanges.value = next);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: sessionChanges,
    redirect: (_, state) => redirectFor(ref.read(sessionProvider), state.uri),
    routes: [
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: Routes.login,
        builder: (_, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.catalog,
        builder: (_, state) => CatalogScreen(
          categoryId: state.uri.queryParameters['categoria'],
          search: state.uri.queryParameters['q'],
          onSale: state.uri.queryParameters['promos'] == '1',
        ),
      ),
      GoRoute(
        path: '/producto/:id',
        // Entra con un fundido corto, para que la foto del producto viaje
        // desde la fila o la tarjeta (ver productPage).
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return productPage(
            context,
            key: state.pageKey,
            child: ProductDetailScreen(
              productId: id,
              // El de la lista que lo abrió (openProduct), si es el mismo.
              initial: switch (state.extra) {
                final Product product when product.id == id => product,
                _ => null,
              },
            ),
          );
        },
      ),
      GoRoute(path: Routes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(
        path: Routes.myOrders,
        builder: (_, state) =>
            MyOrdersScreen(newOrderId: state.uri.queryParameters['nuevo']),
      ),
      GoRoute(
        path: Routes.myAccount,
        builder: (_, state) => MyAccountScreen(
          from: state.uri.queryParameters['from'],
          codesFirst: state.uri.queryParameters['seccion'] == 'codigos',
        ),
      ),
      GoRoute(
        path: Routes.myRewards,
        builder: (_, _) => const MyRewardsScreen(),
      ),
      GoRoute(
        path: Routes.myAddresses,
        builder: (_, _) => const MyAddressesScreen(),
      ),
      // Solo en debug: en los builds de release esta ruta no existe.
      if (kDebugMode)
        GoRoute(
          path: Routes.showcase,
          builder: (_, _) => const ShowcaseScreen(),
        ),
      // Grupo /admin: un layout común con la navegación entre secciones.
      ShellRoute(
        builder: (_, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          for (final section in AdminSection.values)
            GoRoute(
              path: section.path,
              builder: (_, _) => switch (section) {
                AdminSection.home => const AdminHomeScreen(),
                AdminSection.orders => const AdminOrdersScreen(),
                AdminSection.products => const AdminProductsScreen(),
                AdminSection.categories => const AdminCategoriesScreen(),
                AdminSection.inventory => const AdminInventoryScreen(),
                AdminSection.promotions => const AdminPromotionsScreen(),
                AdminSection.vip => const AdminVipScreen(),
                AdminSection.rewards => const AdminRewardsSummaryScreen(),
                AdminSection.store => const AdminStoreScreen(),
                AdminSection.team => const AdminTeamScreen(),
              },
            ),
          GoRoute(
            path: Routes.adminPickup,
            builder: (_, _) => const AdminPickupScreen(),
          ),
          GoRoute(
            path: Routes.adminPromoCodes,
            builder: (_, _) => const AdminPromoCodesScreen(),
          ),
          GoRoute(
            path: Routes.adminBanners,
            builder: (_, _) => const AdminBannersScreen(),
          ),
          GoRoute(
            path: Routes.adminRewardRules,
            builder: (_, _) => const AdminRewardRulesScreen(),
          ),
          GoRoute(
            path: Routes.adminRewardItems,
            builder: (_, _) => const AdminRewardItemsScreen(),
          ),
          GoRoute(
            path: Routes.adminRewardCustomers,
            builder: (_, _) => const AdminRewardCustomersScreen(),
          ),
          GoRoute(
            path: Routes.adminRewardDeliver,
            builder: (_, _) => const AdminDeliverVoucherScreen(),
          ),
          GoRoute(
            path: Routes.adminRewardSettings,
            builder: (_, _) => const AdminRewardSettingsScreen(),
          ),
          GoRoute(
            path: Routes.adminRoles,
            builder: (_, _) => const AdminRolesScreen(),
          ),
          GoRoute(
            path: Routes.adminNoAccess,
            builder: (_, state) => AdminNoAccessScreen(
              section: state.uri.queryParameters['seccion'],
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (_, _) => const NotFoundScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});
