import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../router/routes.dart';
import '../../../session/session_provider.dart';
import '../shared/panel_tabs.dart';

/// Las pestañas de Recompensas: cada una es una ruta.
const rewardsTabs = <PanelTab>[
  (label: 'Resumen', icon: Icons.insights_outlined, path: Routes.adminRewards),
  (label: 'Reglas', icon: Icons.rule_outlined, path: Routes.adminRewardRules),
  (
    label: 'Catálogo',
    icon: Icons.card_giftcard_outlined,
    path: Routes.adminRewardItems,
  ),
  (
    label: 'Clientes',
    icon: Icons.people_outline,
    path: Routes.adminRewardCustomers,
  ),
  (
    label: 'Entregar vale',
    icon: Icons.qr_code_scanner_outlined,
    path: Routes.adminRewardDeliver,
  ),
  (
    label: 'Configuración',
    icon: Icons.tune_outlined,
    path: Routes.adminRewardSettings,
  ),
];

/// [rewardsTabs] con solo las que la sesión puede abrir: quien solo
/// entrega vales ve "Entregar vale"; quien no entrega, no la ve. Con una
/// sola pestaña, ninguna.
class RewardsTabs extends ConsumerWidget {
  const RewardsTabs({super.key, required this.current});

  /// La ruta de la pestaña abierta.
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);
    // El resumen se abre con ver: la sección también abre con entregar.
    final tabs = [
      for (final tab in rewardsTabs)
        if (tab.path == Routes.adminRewards
            ? Routes.allows(permissions, Routes.adminRewardRules)
            : Routes.allows(permissions, tab.path))
          tab,
    ];
    if (tabs.length < 2) return const SizedBox.shrink();
    return PanelTabs(tabs: tabs, current: current);
  }
}
