import 'dart:convert';
import 'dart:io';

import 'src/auth/firebase_authentication_handler.dart';
import 'src/auth/firebase_token_verifier.dart';
import 'src/auth/google_public_keys.dart';
import 'src/auth/guards.dart';
import 'src/banners/banners_routes.dart';
import 'src/banners/banners_service.dart';
import 'src/categories/categories_routes.dart';
import 'src/categories/categories_service.dart';
import 'src/common/api_route.dart';
import 'src/common/cors.dart';
import 'src/generated/serverpod.dart';
import 'src/inventory/inventory_routes.dart';
import 'src/inventory/inventory_service.dart';
import 'src/inventory/stock_alerts.dart';
import 'src/orders/delivery_fee_routes.dart';
import 'src/orders/delivery_fee_service.dart';
import 'src/orders/orders_routes.dart';
import 'src/orders/orders_service.dart';
import 'src/orders/push_delivery_fee_notifier.dart';
import 'src/orders/push_order_status_notifier.dart';
import 'src/products/catalog_link_targets.dart';
import 'src/products/products_routes.dart';
import 'src/products/products_service.dart';
import 'src/staff/audit_log_repository.dart';
import 'src/staff/db_authorization_service.dart';
import 'src/staff/roles_service.dart';
import 'src/staff/staff_bootstrap.dart';
import 'src/staff/staff_routes.dart';
import 'src/staff/staff_service.dart';
import 'src/promo_codes/db_code_benefits.dart';
import 'src/promo_codes/promo_codes_routes.dart';
import 'src/promo_codes/promo_codes_service.dart';
import 'src/promotions/audience/everyone_audience_rule.dart';
import 'src/promotions/audience/selected_audience_rule.dart';
import 'src/promotions/audience/vip_audience_rule.dart';
import 'src/promotions/promotions_routes.dart';
import 'src/promotions/promotions_service.dart';
import 'src/push/fcm_push_sender.dart';
import 'src/push/google_access_tokens.dart';
import 'src/push/push_sender.dart';
import 'src/rewards/db_voucher_benefits.dart';
import 'src/rewards/reward_ledger.dart';
import 'src/rewards/rewards_account_events.dart';
import 'src/rewards/rewards_admin_service.dart';
import 'src/rewards/rewards_order_events.dart';
import 'src/rewards/rewards_push.dart';
import 'src/rewards/rewards_routes.dart';
import 'src/rewards/rewards_service.dart';
import 'src/stats/providers/expiring_products_report_provider.dart';
import 'src/stats/providers/fulfillment_report_provider.dart';
import 'src/stats/providers/low_stock_report_provider.dart';
import 'src/stats/providers/order_status_report_provider.dart';
import 'src/stats/providers/overview_report_provider.dart';
import 'src/stats/providers/sales_report_provider.dart';
import 'src/stats/providers/top_products_report_provider.dart';
import 'src/stats/stats_routes.dart';
import 'src/store/store_routes.dart';
import 'src/store/store_delivery_rates.dart';
import 'src/store/store_settings_service.dart';
import 'src/users/address_book_delivery.dart';
import 'src/users/users_routes.dart';
import 'src/users/users_service.dart';
import 'src/vip/vip_promotion_announcer.dart';
import 'src/vip/vip_routes.dart';
import 'src/vip/vip_service.dart';
import 'src/vip/vip_shopper_resolver.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // El project id sale de passwords.yaml, que el pod carga al crearse; el
  // handler de autenticación lo usa recién con la primera petición.
  late final FirebaseTokenVerifier verifier;

  // Serverpod ya trae configurados el Protocol y los Endpoints generados.
  final pod = Serverpod(
    args,
    authenticationHandler: (session, token) =>
        firebaseAuthenticationHandler(verifier)(session, token),
  );

  final projectId = _firebaseProjectId(pod);
  verifier = FirebaseTokenVerifier(
    projectId: projectId,
    keys: GooglePublicKeys(),
  );

  final stockAlerts = StockAlerts();
  const sales = SalesReportProvider();

  // Qué puede hacer cada persona del personal: su rol, leído de la base en
  // cada petición. Cada dominio protege sus rutas con un permiso.
  final guards = Guards(
    verifier: verifier,
    authorization: const DbAuthorizationService(),
  );

  // Los avisos push (FCM): las promociones VIP y los cambios de estado de
  // los pedidos. Sin credenciales, no manda nada.
  final push = _pushSender(pod, projectId);

  // Quién es cada cliente (VIP o no) y qué audiencias de promociones puede
  // usar. Un segmento nuevo es una regla más en esta lista.
  const vips = VipService();
  const shoppers = VipShopperResolver(vips);
  // Las recompensas: un solo libro de puntos para todo el servidor.
  final ledger = RewardLedger();
  final promotions = PromotionsService(
    audienceRules: const [
      EveryoneAudienceRule(),
      VipAudienceRule(),
      SelectedAudienceRule(),
    ],
    // Una promoción VIP que ya rige se avisa por push a los VIP (la de
    // clientes elegidos, solo a ellos).
    announcer: VipPromotionAnnouncer(
      sender: push,
      run: pod.withSession,
      vips: vips,
    ),
    // Las promociones de un código, para quien lo activó (con usos y sin
    // vencer).
    codeBenefits: DbCodeBenefits(),
  );

  final orders = OrdersService(
    pricing: promotions,
    // Cada cambio de estado se avisa por push al cliente.
    notifier: PushOrderStatusNotifier(sender: push, run: pod.withSession),
    // Un pedido entregado da puntos de recompensas.
    events: RewardsOrderEvents(
      ledger: ledger,
      vips: vips,
      push: RewardsPush(sender: push, run: pod.withSession),
    ),
    // Los vales de recompensas en el carrito y al pedir.
    vouchers: DbVoucherBenefits(ledger: ledger),
    // La dirección guardada que el cliente elige al pedir.
    addresses: const AddressBookDelivery(),
    // La tarifa del delivery de la tienda, para el estimado del envío.
    rates: const StoreDeliveryRates(),
  );

  // CORS para la app Flutter web, que corre en otro origen. En `/` envuelve a
  // los middlewares de cada dominio (p. ej. el de Firebase en `/users`).
  pod.webServer.addMiddleware(
    corsMiddleware(
      allowedOrigins(
        development: pod.runMode == 'development',
        extra: (Platform.environment['ALLOWED_ORIGINS'] ?? '').split(','),
      ),
    ),
    '/',
  );

  // Un dominio por bloque de rutas.
  addUsersRoutes(
    pod.webServer,
    guards: guards,
    shoppers: shoppers,
    // Crear la cuenta y completarla dan sus hitos de recompensas.
    users: UsersService(events: RewardsAccountEvents(ledger: ledger)),
  );
  addRoutes(pod.webServer, [
    ...categoriesRoutes(CategoriesService(), guards),
    ...storeRoutes(const StoreSettingsService(), guards),
    ...productsRoutes(
      ProductsService(pricing: promotions),
      guards,
      shoppers: shoppers,
    ),
    ...promotionsRoutes(promotions, guards, shoppers: shoppers),
    ...promoCodesRoutes(PromoCodesService(), guards, shoppers: shoppers),
    ...inventoryRoutes(const InventoryService(), stockAlerts, guards),
    ...ordersRoutes(orders, guards, shoppers: shoppers),
    // El envío acordado: la tienda propone y el cliente responde; los avisos
    // van por push como los de estado.
    ...deliveryFeeRoutes(
      DeliveryFeeService(
        orders: orders,
        notifier: PushDeliveryFeeNotifier(sender: push, run: pod.withSession),
      ),
      guards,
    ),
    ...vipRoutes(vips, guards),
    // Los banners de la portada (con promotions.manage).
    ...bannersRoutes(
      // El destino de cada banner se revisa contra el catálogo.
      BannersService(targets: const CatalogLinkTargets()),
      guards,
    ),
    ...rewardsRoutes(
      RewardsService(ledger: ledger, vips: vips),
      guards,
      admin: RewardsAdminService(
        ledger: ledger,
        audit: const DbAuditLogRepository(),
      ),
    ),
    ...staffRoutes(
      roles: const RolesService(),
      staff: const StaffService(),
      audit: const DbAuditLogRepository(),
      guards: guards,
    ),
    // Cada reporte se inyecta por separado: cambiar una estrategia es cambiar
    // la clase que se pasa aquí.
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
  ]);

  await pod.start();

  // Una base nueva arranca sin roles: el Administrador y las plantillas. Y
  // el primer administrador, si está configurado.
  await pod.withSession((session) async {
    const bootstrap = StaffBootstrap();
    await bootstrap.ensureRoles(session);
    final email = _firstAdminEmail(pod);
    if (email == null) return;
    try {
      final added = await bootstrap.seedFirstAdmin(session, email);
      session.log(
        added
            ? 'Primer administrador agregado: $email'
            : 'Primer administrador: $email ya estaba en el personal',
      );
    } on ArgumentError {
      session.log(
        'firstAdminEmail no es un correo válido: no se agregó a nadie',
        level: LogLevel.warning,
      );
    }
  });
}

/// El correo del primer administrador: `firstAdminEmail` en
/// config/passwords.yaml o la variable de entorno FIRST_ADMIN_EMAIL. Solo se
/// usa si ese correo todavía no está en el personal.
String? _firstAdminEmail(Serverpod pod) {
  final email =
      (pod.getPassword('firstAdminEmail') ??
              Platform.environment['FIRST_ADMIN_EMAIL'])
          ?.trim();
  return email == null || email.isEmpty ? null : email;
}

/// El envío push con FCM, si hay una cuenta de servicio configurada:
/// `fcmServiceAccountFile` en config/passwords.yaml (o la variable
/// FCM_SERVICE_ACCOUNT_FILE) con la ruta de su JSON. Sin eso, o si no se
/// puede leer, el servidor arranca igual, sin avisos push. El contenido del
/// archivo es un secreto: nunca va al log.
PushSender _pushSender(Serverpod pod, String firebaseProjectId) {
  final path =
      (pod.getPassword('fcmServiceAccountFile') ??
              Platform.environment['FCM_SERVICE_ACCOUNT_FILE'])
          ?.trim();
  if (path == null || path.isEmpty) {
    stdout.writeln(
      'Aviso push desactivado: falta fcmServiceAccountFile en '
      'config/passwords.yaml (o FCM_SERVICE_ACCOUNT_FILE).',
    );
    return const DisabledPushSender();
  }
  final ServiceAccount account;
  try {
    account = ServiceAccount.fromJson(
      jsonDecode(File(path).readAsStringSync()),
    );
  } on Object catch (e) {
    stderr.writeln(
      'Aviso push desactivado: no se pudo leer la cuenta de servicio de '
      '$path (${e.runtimeType}).',
    );
    return const DisabledPushSender();
  }
  if (account.projectId != firebaseProjectId) {
    stderr.writeln(
      'Atención: la cuenta de servicio es del proyecto ${account.projectId} '
      'y los ID tokens, de $firebaseProjectId.',
    );
  }
  return FcmPushSender(
    projectId: account.projectId,
    accessTokens: GoogleAccessTokens(account, scope: FcmPushSender.scope),
  );
}

/// El proyecto de Firebase cuyos ID tokens se aceptan: `firebaseProjectId` en
/// config/passwords.yaml o la variable de entorno FIREBASE_PROJECT_ID.
String _firebaseProjectId(Serverpod pod) {
  final projectId =
      pod.getPassword('firebaseProjectId') ??
      Platform.environment['FIREBASE_PROJECT_ID'];
  if (projectId == null || projectId.trim().isEmpty) {
    throw StateError(
      'Falta el project id de Firebase: agrega firebaseProjectId en '
      'config/passwords.yaml o define FIREBASE_PROJECT_ID.',
    );
  }
  return projectId.trim();
}
