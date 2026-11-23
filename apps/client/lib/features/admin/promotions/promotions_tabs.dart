import 'package:flutter/material.dart';

import '../../../router/routes.dart';
import '../shared/panel_tabs.dart';

/// Las vistas de Promociones: las promociones, los códigos que las dan y los
/// banners de la portada.
const promotionsTabs = <PanelTab>[
  (
    label: 'Promociones',
    icon: Icons.local_offer_outlined,
    path: Routes.adminPromotions,
  ),
  (
    label: 'Códigos',
    icon: Icons.confirmation_number_outlined,
    path: Routes.adminPromoCodes,
  ),
  (
    label: 'Banners',
    icon: Icons.view_carousel_outlined,
    path: Routes.adminBanners,
  ),
];
