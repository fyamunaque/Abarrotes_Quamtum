import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../router/route_guard.dart';
import '../../router/routes.dart';
import '../../session/session.dart';
import '../../session/session_provider.dart';
import '../../theme/neils_theme.dart';
import '../shared/account.dart';
import '../shared/appearance_controls.dart';
import '../shared/brand.dart';
import '../shared/page_title.dart';

/// Las secciones del panel, en el orden de la navegación.
enum AdminSection {
  home(
    Routes.admin,
    'Inicio',
    Icons.space_dashboard_outlined,
    Icons.space_dashboard,
  ),
  orders(
    Routes.adminOrders,
    'Pedidos',
    Icons.receipt_long_outlined,
    Icons.receipt_long,
  ),
  products(
    Routes.adminProducts,
    'Productos',
    Icons.inventory_2_outlined,
    Icons.inventory_2,
  ),
  categories(
    Routes.adminCategories,
    'Categorías',
    Icons.category_outlined,
    Icons.category,
  ),
  inventory(
    Routes.adminInventory,
    'Inventario',
    Icons.swap_vert,
    Icons.swap_vert,
  ),
  promotions(
    Routes.adminPromotions,
    'Promociones',
    Icons.sell_outlined,
    Icons.sell,
    shortLabel: 'Promos',
  ),
  vip(
    Routes.adminVip,
    'Clientes VIP',
    Icons.workspace_premium_outlined,
    Icons.workspace_premium,
    shortLabel: 'VIP',
  ),
  rewards(
    Routes.adminRewards,
    'Recompensas',
    Icons.redeem_outlined,
    Icons.redeem,
    shortLabel: 'Puntos',
  ),

  store(
    Routes.adminStore,
    'Tienda',
    Icons.storefront_outlined,
    Icons.storefront,
  ),

  /// Las personas del equipo y, en otra pestaña, los roles: un solo destino
  /// para no sumar dos a la barra del teléfono.
  team(
    Routes.adminTeam,
    'Equipo',
    Icons.groups_outlined,
    Icons.groups,
    alsoAt: [Routes.adminRoles],
  );

  const AdminSection(
    this.path,
    this.label,
    this.icon,
    this.selectedIcon, {
    this._shortLabel,
    this.alsoAt = const [],
  });

  final String path;
  final String label;
  final String? _shortLabel;
  final IconData icon;
  final IconData selectedIcon;

  /// Otras rutas que se marcan como esta sección.
  final List<String> alsoAt;

  /// Para la barra de abajo del teléfono, donde cada destino tiene poco
  /// ancho.
  String get shortLabel => _shortLabel ?? label;

  /// El inicio es solo /admin; las demás cuentan también sus subrutas.
  bool _matches(String path) => this == home
      ? path == this.path
      : [
          this.path,
          ...alsoAt,
        ].any((base) => path == base || path.startsWith('$base/'));

  /// La sección de [path], o null si no es de ninguna ("Sin acceso").
  static AdminSection? of(String path) =>
      values.where((section) => section._matches(path)).firstOrNull;

  /// Las secciones que ve [session]: las de sus permisos
  /// (`Routes.permissionsFor`). Mientras la sesión carga, ninguna.
  static List<AdminSection> visibleTo(Session session) => switch (session) {
    SignedIn(:final user) => [
      for (final section in values)
        if (canOpenPanel(user, section.path)) section,
    ],
    _ => const [],
  };
}

/// Layout común de /admin, con el tema calmado del panel. Solo se llega aquí
/// con una sesión del personal, o mientras la sesión carga (ver
/// route_guard.dart): en ese caso muestra un indicador hasta que el guard
/// decide.
///
/// La navegación muestra solo las secciones de los permisos de la sesión.
/// Desde [wideFrom] es un riel a la izquierda; por debajo, una barra abajo,
/// que necesita al menos dos secciones y una elegida: si no (una sola
/// sección, o "Sin acceso"), no hay barra. La barra lleva hasta
/// [barDestinations]: con más secciones, las primeras y "Más", que abre las
/// demás.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  /// La ruta actual, para marcar la sección.
  final String location;
  final Widget child;

  static const wideFrom = 840.0;

  /// Desde este ancho, el menú lateral lleva los textos al lado del ícono.
  static const extendedFrom = 1200.0;

  /// Cuántos destinos entran en la barra del teléfono (Material recomienda
  /// de 3 a 5).
  static const barDestinations = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= wideFrom;
    final extended = width >= extendedFrom;
    final sections = AdminSection.visibleTo(session);
    final selected = AdminSection.of(location);
    final selectedIndex = selected == null ? -1 : sections.indexOf(selected);
    void go(int index) => context.go(sections[index].path);

    final content = switch (session) {
      SignedIn() => child,
      _ => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
      ),
    };

    return PageTitle(
      title: '${selected?.label ?? 'Sin acceso'} · Panel',
      child: Theme(
        data: neilsAdminTheme(Theme.of(context)),
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            title: const PanelBrand(),
            actions: [
              TextButton(
                onPressed: () => context.go(Routes.home),
                child: const Text('Ir a la tienda'),
              ),
              const AppearanceButton(),
              if (session case SignedIn(:final user))
                AccountActions(user, inPanel: true),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: wide && sections.isNotEmpty
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: selectedIndex < 0 ? null : selectedIndex,
                        onDestinationSelected: go,
                        extended: extended,
                        minExtendedWidth: 220,
                        // Con el menú ancho, el texto va al lado del ícono.
                        labelType: extended
                            ? NavigationRailLabelType.none
                            : NavigationRailLabelType.all,
                        destinations: [
                          for (final section in sections)
                            NavigationRailDestination(
                              icon: Icon(section.icon),
                              selectedIcon: Icon(section.selectedIcon),
                              label: Text(section.label),
                            ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: content),
                    ],
                  )
                : content,
          ),
          bottomNavigationBar: wide || sections.length < 2 || selectedIndex < 0
              ? null
              : _BottomBar(
                  sections: sections,
                  selectedIndex: selectedIndex,
                  onSelected: go,
                ),
        ),
      ),
    );
  }
}

/// La barra de abajo del teléfono. Si las secciones no entran
/// ([AdminShell.barDestinations]), las primeras y "Más": abre una hoja con
/// las demás, y se marca cuando la sección actual es una de ellas.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.sections,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AdminSection> sections;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final overflows = sections.length > AdminShell.barDestinations;
    final shown = overflows ? AdminShell.barDestinations - 1 : sections.length;
    final more = shown;

    Future<void> openMore() async {
      final index = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = shown; i < sections.length; i++)
                ListTile(
                  leading: Icon(
                    i == selectedIndex
                        ? sections[i].selectedIcon
                        : sections[i].icon,
                  ),
                  title: Text(sections[i].label),
                  selected: i == selectedIndex,
                  onTap: () => Navigator.of(context).pop(i),
                ),
            ],
          ),
        ),
      );
      if (index != null) onSelected(index);
    }

    return NavigationBar(
      selectedIndex: selectedIndex < shown ? selectedIndex : more,
      onDestinationSelected: (index) =>
          overflows && index == more ? openMore() : onSelected(index),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: [
        for (final section in sections.take(shown))
          NavigationDestination(
            icon: Icon(section.icon),
            selectedIcon: Icon(section.selectedIcon),
            label: section.shortLabel,
            tooltip: section.label,
          ),
        if (overflows)
          const NavigationDestination(
            icon: Icon(Icons.more_horiz),
            label: 'Más',
            tooltip: 'Más secciones',
          ),
      ],
    );
  }
}

/// El logo y "Panel de la tienda", arriba del panel. El espacio se encoge
/// con el título: en un teléfono angosto solo entra el logo y, si ni eso
/// (a 320 px con el texto agrandado, las acciones se llevan casi todo), el
/// logo se achica.
class PanelBrand extends StatelessWidget {
  const PanelBrand({super.key});

  /// Desde este ancho entra, después del logo, algo del título.
  static const titleFrom = 120.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < titleFrom
        ? const Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(fit: BoxFit.scaleDown, child: NeilsLogo()),
          )
        : const Row(
            children: [
              NeilsLogo(),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Text(
                    'Panel de la tienda',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
  );
}
