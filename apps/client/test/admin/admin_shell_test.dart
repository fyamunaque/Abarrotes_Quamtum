import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/app.dart';
import 'package:neils/features/admin/admin_shell.dart';
import 'package:neils/features/shared/brand.dart';
import 'package:neils/router/router.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/theme/brand_colors.dart';
import 'package:neils/theme/palette.dart';

import '../support.dart';

void main() {
  useBundledFonts();

  Future<GoRouter> pumpPanel(
    WidgetTester tester, {
    double width = 1280,
    String at = '/admin/productos',
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(
            () => TestSession(signedInAs(UserRole.staff)),
          ),
        ],
        child: const NeilsApp(),
      ),
    );
    final router = ProviderScope.containerOf(
      tester.element(find.byType(NeilsApp)),
    ).read(routerProvider)..go(at);
    await tester.pumpAndSettle();
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  test('cada ruta marca su sección', () {
    expect(AdminSection.of('/admin'), AdminSection.home);
    // "Sin acceso" no es ninguna.
    expect(AdminSection.of('/admin/sin-acceso'), isNull);
    expect(AdminSection.of('/admin/pedidos'), AdminSection.orders);
    expect(AdminSection.of('/admin/promociones/x'), AdminSection.promotions);
    expect(AdminSection.of('/admin/clientes-vip'), AdminSection.vip);
    // Los roles son una pestaña del equipo.
    expect(AdminSection.of('/admin/equipo'), AdminSection.team);
    expect(AdminSection.of('/admin/roles'), AdminSection.team);
  });

  test('el equipo solo se ve con staff.manage', () {
    expect(
      AdminSection.visibleTo(signedInAs(UserRole.admin)),
      AdminSection.values,
    );
    expect(
      AdminSection.visibleTo(signedInAs(UserRole.staff)),
      isNot(contains(AdminSection.team)),
    );
    expect(AdminSection.visibleTo(const SessionLoading()), isEmpty);
  });

  test('cada uno ve las secciones de sus permisos', () {
    expect(AdminSection.visibleTo(signedInWith(cashierPermissions)), [
      AdminSection.orders,
      AdminSection.products,
    ]);
    expect(AdminSection.visibleTo(signedInWith(storekeeperPermissions)), [
      AdminSection.home,
      AdminSection.products,
      AdminSection.inventory,
    ]);
  });

  testWidgets('en escritorio, un riel a la izquierda con la sección marcada', (
    tester,
  ) async {
    final router = await pumpPanel(tester);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, AdminSection.products.index);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    expect(location(router), '/admin/pedidos');
  });

  testWidgets('en el teléfono, una barra abajo', (tester) async {
    final router = await pumpPanel(tester, width: 375);

    expect(find.byType(NavigationRail), findsNothing);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, AdminSection.products.index);

    // Staff ve 7 secciones: entran 4 y "Más", que abre las demás.
    expect(bar.destinations, hasLength(AdminShell.barDestinations));
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Promociones'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Tienda'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Promociones'));
    await tester.pumpAndSettle();
    expect(location(router), '/admin/promociones');
    // La sección está en "Más": se marca "Más".
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      AdminShell.barDestinations - 1,
    );
  });

  testWidgets('el panel usa la paleta calmada: lo elegido en rojo claro', (
    tester,
  ) async {
    await pumpPanel(tester);

    final theme = Theme.of(tester.element(find.byType(NavigationRail)));
    expect(theme.navigationRailTheme.indicatorColor, NeilsColors.primaryTint);
    expect(theme.chipTheme.selectedColor, NeilsColors.primaryTint);
    // Tarjetas blancas con un borde fino, sin sombra.
    expect(theme.cardTheme.color, Colors.white);
    expect(theme.cardTheme.elevation, 0);
    expect(
      (theme.cardTheme.shape as RoundedRectangleBorder).side.color,
      NeilsPalette.light.line,
    );
  });

  testWidgets('desde 1200 px el menú lleva los textos al lado', (tester) async {
    await pumpPanel(tester, width: 1280);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
  });

  testWidgets('entre 840 y 1200 px, el menú angosto con los textos abajo', (
    tester,
  ) async {
    await pumpPanel(tester, width: 1000);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(rail.labelType, NavigationRailLabelType.all);
  });

  for (final width in [320.0, 375.0, 840.0, 1280.0]) {
    testWidgets('a $width px entra sin desbordarse', (tester) async {
      for (final section in AdminSection.values) {
        await pumpPanel(tester, width: width, at: section.path);
        expect(tester.takeException(), isNull, reason: section.path);
      }
    });
  }

  testWidgets('a 320 px y con el texto al 130 %, la barra de arriba entra', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpPanel(tester, width: 320);

    expect(tester.takeException(), isNull);
    expect(find.byType(NeilsLogo), findsOneWidget);
  });

  testWidgets('con muy poco espacio, el logo se achica en vez de salirse', (
    tester,
  ) async {
    // Lo que le queda a la marca a 320 px con el texto al 130 %. El logo
    // ya cargado: antes de cargar no tiene ancho.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 45.8, child: PanelBrand()),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/neils_logo.png'),
        tester.element(find.byType(PanelBrand)),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('el menú del panel va sobre surfaceAlt', (tester) async {
    await pumpPanel(tester, width: 1280);

    final theme = Theme.of(tester.element(find.byType(NavigationRail)));
    expect(
      theme.navigationRailTheme.backgroundColor,
      NeilsPalette.light.surfaceAlt,
    );
  });
}
