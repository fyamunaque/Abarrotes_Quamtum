import 'package:flutter/material.dart';

import '../../../router/routes.dart';
import '../shared/panel_tabs.dart';

/// Las pestañas de Recompensas: cada una es una ruta.
const rewardsTabs = <PanelTab>[
  (label: 'Resumen', icon: Icons.insights_outlined, path: Routes.adminRewards),
  (label: 'Reglas', icon: Icons.rule_outlined, path: Routes.adminRewardRules),
  (
    label: 'Clientes',
    icon: Icons.people_outline,
    path: Routes.adminRewardCustomers,
  ),
  (
    label: 'Configuración',
    icon: Icons.tune_outlined,
    path: Routes.adminRewardSettings,
  ),
];
