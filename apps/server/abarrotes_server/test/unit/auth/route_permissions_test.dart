import 'package:abarrotes_server/src/auth/guards.dart';
import 'package:abarrotes_server/src/banners/banners_routes.dart';
import 'package:abarrotes_server/src/banners/banners_service.dart';
import 'package:abarrotes_server/src/categories/categories_routes.dart';
import 'package:abarrotes_server/src/categories/categories_service.dart';
import 'package:abarrotes_server/src/common/api_route.dart';
import 'package:abarrotes_server/src/inventory/inventory_routes.dart';
import 'package:abarrotes_server/src/inventory/inventory_service.dart';
import 'package:abarrotes_server/src/inventory/stock_alerts.dart';
import 'package:abarrotes_server/src/orders/delivery_fee_routes.dart';
import 'package:abarrotes_server/src/orders/delivery_fee_service.dart';
import 'package:abarrotes_server/src/orders/orders_routes.dart';
import 'package:abarrotes_server/src/orders/orders_service.dart';
import 'package:abarrotes_server/src/products/products_routes.dart';
import 'package:abarrotes_server/src/products/products_service.dart';
import 'package:abarrotes_server/src/promo_codes/promo_codes_routes.dart';
import 'package:abarrotes_server/src/promo_codes/promo_codes_service.dart';
import 'package:abarrotes_server/src/promotions/promotions_routes.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:abarrotes_server/src/rewards/rewards_admin_service.dart';
import 'package:abarrotes_server/src/rewards/rewards_routes.dart';
import 'package:abarrotes_server/src/rewards/rewards_service.dart';
import 'package:abarrotes_server/src/staff/audit_log_repository.dart';
import 'package:abarrotes_server/src/staff/permissions.dart';
import 'package:abarrotes_server/src/staff/roles_service.dart';
import 'package:abarrotes_server/src/staff/staff_routes.dart';
import 'package:abarrotes_server/src/staff/staff_service.dart';
import 'package:abarrotes_server/src/stats/providers/expiring_products_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/fulfillment_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/low_stock_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/order_status_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/overview_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/sales_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/top_products_report_provider.dart';
import 'package:abarrotes_server/src/stats/stats_routes.dart';
import 'package:abarrotes_server/src/store/store_routes.dart';
import 'package:abarrotes_server/src/store/store_settings_service.dart';
import 'package:abarrotes_server/src/users/address_book_service.dart';
import 'package:abarrotes_server/src/users/addresses_routes.dart';
import 'package:abarrotes_server/src/users/users_routes.dart';
import 'package:abarrotes_server/src/users/users_service.dart';
import 'package:abarrotes_server/src/vip/vip_routes.dart';
import 'package:abarrotes_server/src/vip/vip_service.dart';
import 'package:serverpod/serverpod.dart' show Route;
import 'package:test/test.dart';

import '../../support/promotions_setup.dart';
import '../../support/staff_setup.dart';
import '../../support/test_tokens.dart';

/// Cada ruta con su protección, armadas como en `server.dart`: ninguna queda
/// protegida solo por "ser del personal". Si se agrega una ruta, hay que
/// decidir aquí su permiso.
void main() {
  /// Lo que pide cada ruta: un permiso ("products.manage"), cualquier
  /// cuenta, el token (la cuenta propia) o nada (pública).
  String protectionOf(String path, Route route) => switch (route) {
    RequirePermission(:final permission) => permissionKey(permission),
    RequireAccount() => 'cuenta',
    // addUsersRoutes pone el middleware de Firebase en /users.
    ApiRoute() when path.startsWith('/users/') => 'token',
    ApiRoute() => 'pública',
    _ => 'otra: ${route.runtimeType}',
  };

  test('el permiso de cada ruta', () {
    final guards = testGuards(generateRsaKeyPair());
    final stockAlerts = StockAlerts();
    const sales = SalesReportProvider();
    final routes = <RouteEntry>[
      ...usersRoutes(const UsersService(), guards, shoppers: testShoppers),
      ...addressesRoutes(const AddressBookService(), guards),
      ...categoriesRoutes(CategoriesService(), guards),
      ...storeRoutes(const StoreSettingsService(), guards),
      ...productsRoutes(
        ProductsService(pricing: testPromotions()),
        guards,
        shoppers: testShoppers,
      ),
      ...promotionsRoutes(testPromotions(), guards, shoppers: testShoppers),
      ...promoCodesRoutes(
        PromoCodesService(),
        guards,
        shoppers: testShoppers,
      ),
      ...inventoryRoutes(const InventoryService(), stockAlerts, guards),
      ...ordersRoutes(
        OrdersService(pricing: testPromotions()),
        guards,
        shoppers: testShoppers,
      ),
      ...deliveryFeeRoutes(
        DeliveryFeeService(orders: OrdersService(pricing: testPromotions())),
        guards,
      ),
      ...vipRoutes(const VipService(), guards),
      ...bannersRoutes(BannersService(), guards),
      ...staffRoutes(
        roles: const RolesService(),
        staff: const StaffService(),
        audit: const DbAuditLogRepository(),
        guards: guards,
      ),
      ...statsRoutes(
        overview: OverviewReportProvider(
          sales: sales,
          orderStatus: const OrderStatusReportProvider(),
          fulfillment: const FulfillmentReportProvider(),
        ),
        sales: sales,
        topProducts: const TopProductsReportProvider(),
        lowStock: LowStockReportProvider(stockAlerts),
        expiring: ExpiringProductsReportProvider(stockAlerts),
        guards: guards,
      ),
      ...rewardsRoutes(
        RewardsService(ledger: RewardLedger(), vips: const VipService()),
        guards,
        admin: RewardsAdminService(
          ledger: RewardLedger(),
          audit: const DbAuditLogRepository(),
        ),
      ),
    ];

    final protections = {
      for (final (path, route) in routes)
        for (final method in route.methods)
          '${method.name.toUpperCase()} $path': protectionOf(path, route),
    };

    expect(protections, {
      'GET /users/me': 'token',
      'PATCH /users/me': 'token',
      'PUT /users/me/devices': 'token',
      'DELETE /users/me/devices': 'token',
      // Las direcciones guardadas: con cuenta.
      'GET /users/me/addresses': 'cuenta',
      'POST /users/me/addresses': 'cuenta',
      'PATCH /users/me/addresses/:id': 'cuenta',
      'DELETE /users/me/addresses/:id': 'cuenta',
      'GET /customers': 'customers.view',
      // Los datos de la tienda: lectura pública.
      'GET /store': 'pública',
      'PATCH /store': 'store.manage',
      // Catálogo: lectura pública, escritura con su permiso.
      'GET /categories': 'pública',
      'GET /categories/:id': 'pública',
      'GET /categories/summary': 'categories.manage',
      'POST /categories': 'categories.manage',
      'PATCH /categories/:id': 'categories.manage',
      'DELETE /categories/:id': 'categories.manage',
      'PUT /categories/:id/image': 'categories.manage',
      'DELETE /categories/:id/image': 'categories.manage',
      'GET /images/categories/:categoryId/:file': 'pública',
      'GET /products': 'pública',
      'GET /products/:id': 'pública',
      'GET /products/frequent': 'cuenta',
      'GET /products/suggested': 'pública',
      'POST /products': 'products.manage',
      'PATCH /products/:id': 'products.manage',
      'DELETE /products/:id': 'products.manage',
      // La foto: se sube con su permiso y se ve como el catálogo.
      'PUT /products/:id/image': 'products.manage',
      'GET /images/products/:productId/:file': 'pública',
      'GET /promotions/active': 'pública',
      'GET /promotions': 'promotions.manage',
      'GET /promotions/:id': 'promotions.manage',
      'POST /promotions': 'promotions.manage',
      'PATCH /promotions/:id': 'promotions.manage',
      'DELETE /promotions/:id': 'promotions.manage',
      'POST /promo-codes/redeem': 'cuenta',
      'GET /promo-codes/mine': 'cuenta',
      'GET /promo-codes': 'promotions.manage',
      'GET /promo-codes/:id': 'promotions.manage',
      'POST /promo-codes': 'promotions.manage',
      'PATCH /promo-codes/:id': 'promotions.manage',
      'DELETE /promo-codes/:id': 'promotions.manage',
      'GET /inventory/movements': 'inventory.view',
      'POST /inventory/movements': 'inventory.adjust',
      'POST /inventory/receipts': 'inventory.adjust',
      'GET /inventory/alerts/low-stock': 'inventory.view',
      'GET /inventory/alerts/expiring': 'inventory.view',
      'POST /orders': 'cuenta',
      // La cotización del carrito: pública, con token si lo hay.
      'POST /orders/quote': 'pública',
      'GET /orders/mine': 'cuenta',
      'GET /orders': 'orders.view',
      'PATCH /orders/:id/status': 'orders.updateStatus',
      // Los banners de la portada: los maneja quien maneja las promociones.
      'GET /banners': 'promotions.manage',
      'POST /banners': 'promotions.manage',
      'PATCH /banners/:id': 'promotions.manage',
      'DELETE /banners/:id': 'promotions.manage',
      'POST /banners/reorder': 'promotions.manage',
      'PUT /banners/:id/image/:variant': 'promotions.manage',
      'DELETE /banners/:id/image/:variant': 'promotions.manage',
      // La portada los lee sin cuenta, y sus imágenes también.
      'GET /banners/active': 'pública',
      'GET /images/banners/:bannerId/:file': 'pública',
      // El envío: la tienda propone y acepta una contrapropuesta; el dueño
      // del pedido acepta, negocia o rechaza (el servicio revisa que sea
      // suyo).
      'POST /orders/:id/delivery-fee': 'orders.updateStatus',
      'POST /orders/:id/delivery-fee/accept-counter': 'orders.updateStatus',
      'POST /orders/:id/delivery-fee/accept': 'cuenta',
      'POST /orders/:id/delivery-fee/counter': 'cuenta',
      'POST /orders/:id/delivery-fee/reject': 'cuenta',
      'GET /vip-customers': 'vip.view',
      'POST /vip-customers': 'vip.manage',
      'DELETE /vip-customers/:id': 'vip.manage',
      'GET /stats/overview': 'stats.view',
      'GET /stats/sales': 'stats.view',
      'GET /stats/top-products': 'stats.view',
      'GET /stats/low-stock': 'stats.view',
      'GET /stats/expiring': 'stats.view',
      'GET /staff/roles': 'staff.manage',
      'GET /staff/roles/:id': 'staff.manage',
      'POST /staff/roles': 'staff.manage',
      'PATCH /staff/roles/:id': 'staff.manage',
      'DELETE /staff/roles/:id': 'staff.manage',
      'GET /staff/members': 'staff.manage',
      'POST /staff/members': 'staff.manage',
      'PATCH /staff/members/:id': 'staff.manage',
      'DELETE /staff/members/:id': 'staff.manage',
      'GET /staff/audit': 'staff.manage',
      // Las recompensas del cliente: su saldo, su historial y quién lo invitó.
      'GET /rewards/me': 'cuenta',
      'GET /rewards/me/entries': 'cuenta',
      'POST /rewards/me/referrer': 'cuenta',
      'GET /rewards/catalog': 'cuenta',
      'POST /rewards/catalog/:id/redeem': 'cuenta',
      'GET /rewards/me/vouchers': 'cuenta',
      // El panel: ver con rewards.view; cambiar con rewards.manage.
      'GET /rewards/settings': 'rewards.view',
      'PATCH /rewards/settings': 'rewards.manage',
      'GET /rewards/rules': 'rewards.view',
      'POST /rewards/rules': 'rewards.manage',
      'PATCH /rewards/rules/:id': 'rewards.manage',
      'DELETE /rewards/rules/:id': 'rewards.manage',
      'GET /rewards/customers': 'rewards.view',
      'GET /rewards/customers/:userId': 'rewards.view',
      'POST /rewards/customers/:userId/adjustments': 'rewards.manage',
      'GET /rewards/summary': 'rewards.view',
      'GET /rewards/items': 'rewards.view',
      'POST /rewards/items': 'rewards.manage',
      'PATCH /rewards/items/:id': 'rewards.manage',
      'PUT /rewards/items/:id/image': 'rewards.manage',
      'DELETE /rewards/items/:id/image': 'rewards.manage',
      'GET /images/rewards/:itemId/:file': 'pública',
      // Entregar vale: rewards.deliver; anular, rewards.manage.
      'GET /rewards/vouchers/by-code/:code': 'rewards.deliver',
      'POST /rewards/vouchers/:id/deliver': 'rewards.deliver',
      'POST /rewards/vouchers/:id/cancel': 'rewards.manage',
    });
  });
}
