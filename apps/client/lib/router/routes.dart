import '../session/staff_permission.dart';

/// Paths de la app. Los públicos van en español, como en la web.
abstract final class Routes {
  static const home = '/';
  static const login = '/login';
  static const register = '/registro';
  static const catalog = '/catalogo';
  static const cart = '/carrito';

  /// El catálogo filtrado por una categoría (`?categoria=<id>`), lo buscado
  /// (`?q=<texto>`) y, con [onSale], solo lo que está en promoción
  /// (`?promos=1`). Sin nada, el catálogo completo.
  static String catalogOf(
    String? categoryId, {
    String? search,
    bool onSale = false,
  }) {
    final query = {
      'categoria': ?categoryId,
      if (search?.trim() case final text? when text.isNotEmpty) 'q': text,
      if (onSale) 'promos': '1',
    };
    return query.isEmpty
        ? catalog
        : Uri(path: catalog, queryParameters: query).toString();
  }

  /// "Promociones": el catálogo con los productos en promoción.
  static const promotions = '/catalogo?promos=1';

  /// El detalle de un producto. Desde una lista se abre con openProduct
  /// (router/navigation.dart).
  static String product(String id) => '/producto/${Uri.encodeComponent(id)}';

  /// Los pedidos de la cuenta: pide haber ingresado (ver route_guard.dart).
  static const myOrders = '/mis-pedidos';

  /// "Mis pedidos" con el aviso de un pedido recién hecho.
  static String myOrdersWithNew(String orderId) =>
      Uri(path: myOrders, queryParameters: {'nuevo': orderId}).toString();

  /// Los datos de la cuenta: el celular, el DNI y los términos. Pide haber
  /// ingresado.
  static const myAccount = '/mi-cuenta';

  /// "Mi cuenta" que, al guardar, vuelve a [from] (p. ej. el carrito).
  static String myAccountFrom(String from) =>
      Uri(path: myAccount, queryParameters: {'from': from}).toString();

  /// "Mis códigos" primero en Mi cuenta: al activar uno, vuelve a [from].
  static String myCodesFrom(String from) => Uri(
    path: myAccount,
    queryParameters: {'from': from, 'seccion': 'codigos'},
  ).toString();

  /// "Mis recompensas": el saldo, el historial y el código para invitar.
  /// Pide haber ingresado.
  static const myRewards = '/recompensas';

  /// "Mis direcciones": las direcciones guardadas, para elegir una al pedir.
  /// Pide haber ingresado.
  static const myAddresses = '/mis-direcciones';

  /// Si [path] pide una cuenta (cualquier rol).
  static bool needsAccount(String path) =>
      path == myOrders ||
      path == myAccount ||
      path == myRewards ||
      path == myAddresses;

  /// Grupo protegido: solo el personal, y cada sección con su permiso (ver
  /// route_guard.dart).
  static const admin = '/admin';
  static const adminOrders = '/admin/pedidos';

  /// Para caja: los pedidos de recojo que se preparan o esperan.
  static const adminPickup = '/admin/pedidos/recoger';
  static const adminProducts = '/admin/productos';
  static const adminCategories = '/admin/categorias';
  static const adminInventory = '/admin/inventario';
  static const adminPromotions = '/admin/promociones';

  /// Los códigos promocionales: con el permiso de las promociones.
  static const adminPromoCodes = '/admin/promociones/codigos';

  /// Los banners de la portada (con promotions.manage, como Promociones).
  static const adminBanners = '/admin/promociones/banners';
  static const adminVip = '/admin/clientes-vip';

  /// Los datos de la tienda: solo con `store.manage`.
  /// Recompensas: el resumen del mes; sus pestañas, las reglas, el
  /// catálogo de premios, los clientes con sus puntos y sus vales, Entregar
  /// vale y la configuración.
  static const adminRewards = '/admin/recompensas';
  static const adminRewardRules = '/admin/recompensas/reglas';
  static const adminRewardItems = '/admin/recompensas/catalogo';
  static const adminRewardDeliver = '/admin/recompensas/entregar';
  static const adminRewardCustomers = '/admin/recompensas/clientes';
  static const adminRewardSettings = '/admin/recompensas/configuracion';

  static const adminStore = '/admin/tienda';

  /// El equipo y sus roles: solo con `staff.manage`.
  static const adminTeam = '/admin/equipo';
  static const adminRoles = '/admin/roles';

  /// "No tienes acceso a esta sección": adonde lleva el guard una sección
  /// del panel sin su permiso.
  static const adminNoAccess = '/admin/sin-acceso';

  /// "No tienes acceso" para la sección [path].
  static String noAccessTo(String path) =>
      Uri(path: adminNoAccess, queryParameters: {'seccion': path}).toString();

  /// Las secciones del panel, en el orden de la navegación.
  static const panelSections = [
    admin,
    adminOrders,
    adminProducts,
    adminCategories,
    adminInventory,
    adminPromotions,
    adminVip,
    adminRewards,
    adminStore,
    adminTeam,
  ];

  /// Lo que pide cada sección del panel además de ser del personal: alguno
  /// de esos permisos, los mismos que piden sus rutas en el servidor.
  static const _panelPermissions = <String, Set<StaffPermission>>{
    adminOrders: {StaffPermission.ordersView},
    adminProducts: {
      StaffPermission.productsView,
      StaffPermission.productsManage,
    },
    adminCategories: {StaffPermission.categoriesManage},
    adminInventory: {StaffPermission.inventoryView},
    adminPromotions: {StaffPermission.promotionsManage},
    adminVip: {StaffPermission.vipView},
    // Entregar vale es lo único de Recompensas que ve quien solo entrega
    // (p. ej. en caja); el resto pide ver. Van antes que la sección, que
    // abre con cualquiera de los dos (ver route_guard.dart).
    adminRewardDeliver: {StaffPermission.rewardsDeliver},
    adminRewardRules: {StaffPermission.rewardsView},
    adminRewardItems: {StaffPermission.rewardsView},
    adminRewardCustomers: {StaffPermission.rewardsView},
    adminRewardSettings: {StaffPermission.rewardsView},
    adminRewards: {StaffPermission.rewardsView, StaffPermission.rewardsDeliver},
    adminStore: {StaffPermission.storeManage},
    adminTeam: {StaffPermission.staffManage},
    adminRoles: {StaffPermission.staffManage},
  };

  /// Los permisos que pide [path] (o una de sus subrutas): con uno alcanza.
  /// El inicio del panel son las estadísticas. Null si basta con ser del
  /// personal ("Sin acceso").
  static Set<StaffPermission>? permissionsFor(String path) {
    if (path == admin) return const {StaffPermission.statsView};
    for (final MapEntry(key: section, value: permissions)
        in _panelPermissions.entries) {
      if (path == section || path.startsWith('$section/')) return permissions;
    }
    return null;
  }

  /// Si con [permissions] se puede abrir [path] del panel (p. ej. para
  /// mostrar un enlace a otra sección).
  static bool allows(Set<StaffPermission> permissions, String path) =>
      permissionsFor(path)?.any(permissions.contains) ?? true;

  /// Vitrina de componentes con datos de ejemplo. Solo existe en debug.
  static const showcase = '/vitrina';

  /// Si [path] es /admin o una de sus subrutas.
  static bool isAdmin(String path) =>
      path == admin || path.startsWith('$admin/');
}
