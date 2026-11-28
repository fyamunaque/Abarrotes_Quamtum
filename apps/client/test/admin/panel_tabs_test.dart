import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/features/admin/shared/panel_tabs.dart';
import 'package:neils/theme/neils_theme.dart';

import '../support.dart';

/// Las pestañas de una sección del panel.
void main() {
  useBundledFonts();

  const tabs = <PanelTab>[
    (label: 'Resumen', icon: Icons.insights_outlined, path: '/a'),
    (label: 'Reglas', icon: Icons.rule_outlined, path: '/b'),
    (label: 'Catálogo', icon: Icons.card_giftcard_outlined, path: '/c'),
    (label: 'Clientes', icon: Icons.people_outline, path: '/d'),
    (label: 'Entregar vale', icon: Icons.qr_code_scanner_outlined, path: '/e'),
    (label: 'Configuración', icon: Icons.tune_outlined, path: '/f'),
  ];

  Future<void> pumpTabs(WidgetTester tester, {required String current}) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: neilsTheme(Brightness.light),
        routerConfig: GoRouter(
          initialLocation: current,
          routes: [
            for (final tab in tabs)
              GoRoute(
                path: tab.path,
                builder: (_, _) => Scaffold(
                  body: Padding(
                    padding: const EdgeInsets.all(16),
                    child: PanelTabs(tabs: tabs, current: tab.path),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('con muchas pestañas en un teléfono, cada nombre en una línea', (
    tester,
  ) async {
    await pumpTabs(tester, current: '/a');

    final oneLine = tester.getSize(find.text('Reglas')).height;
    for (final tab in tabs) {
      expect(
        tester.getSize(find.text(tab.label)).height,
        oneLine,
        reason: tab.label,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('la pestaña abierta queda a la vista', (tester) async {
    await pumpTabs(tester, current: '/f');

    final open = tester.getRect(find.text('Configuración'));
    expect(open.left, greaterThanOrEqualTo(0));
    expect(open.right, lessThanOrEqualTo(390));
  });
}
