import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../common/page_list.dart';
import '../../../rewards/rewards.dart';
import '../../../router/routes.dart';
import '../../../session/session_provider.dart';
import '../../../session/staff_permission.dart';
import '../../rewards/points_format.dart';
import '../shared/admin_page.dart';
import '../shared/admin_table.dart';
import '../shared/panel_note.dart';
import '../shared/refresh_button.dart';
import 'reward_item_form.dart';
import 'rewards_tabs.dart';

/// Recompensas › Catálogo: lo que se canjea con puntos. Cada premio con su
/// tipo, su costo, el stock y cuántos vales se dieron; con `rewards.manage`,
/// crearlos, editarlos (con su foto) y apagarlos. No se borran: sus vales
/// los nombran.
class AdminRewardItemsScreen extends ConsumerWidget {
  const AdminRewardItemsScreen({super.key});

  Future<void> _open(
    BuildContext context, {
    AdminRewardItem? item,
    required bool canManage,
  }) => showAdminForm<void>(
    context,
    title: item == null ? 'Nuevo premio' : item.name,
    builder: (_) => RewardItemForm(item: item, canManage: canManage),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref
        .watch(permissionsProvider)
        .contains(StaffPermission.rewardsManage);
    final items = ref.watch(adminRewardItemsProvider);
    return AdminPage(
      title: 'Recompensas',
      actions: [
        RefreshButton(
          onRefresh: () => ref.refresh(adminRewardItemsProvider.future),
        ),
        if (canManage)
          FilledButton.icon(
            onPressed: () => _open(context, canManage: true),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo premio'),
          ),
      ],
      children: [
        const RewardsTabs(current: Routes.adminRewardItems),
        const SizedBox(height: 16),
        PanelNote(
          'Lo que los clientes canjean con sus puntos: cada canje deja un vale. '
          'Un premio no se borra; apágalo para que no se pueda canjear más.'
          '${canManage ? '' : ' Tu rol puede ver el catálogo, pero no '
                    'cambiarlo.'}',
        ),
        const SizedBox(height: 16),
        AdminTable<AdminRewardItem>(
          value: items.whenData(
            (list) => PageList(list, total: list.length, pageSize: 1000),
          ),
          columns: [
            AdminColumn('Premio', (item) => Text(item.name), flex: 4),
            AdminColumn(
              'Tipo',
              (item) => Text(itemTypeLabel(item.type)),
              flex: 3,
            ),
            AdminColumn(
              'Puntos',
              (item) => Text(formatPoints(item.pointsCost)),
              flex: 2,
            ),
            AdminColumn(
              'Stock',
              (item) =>
                  Text(item.stock == null ? 'Sin límite' : '${item.stock}'),
              flex: 2,
            ),
            AdminColumn('Canjes', (item) => Text('${item.redeemed}'), flex: 2),
            AdminColumn(
              'Estado',
              (item) => Text(item.active ? 'Activo' : 'Apagado'),
              flex: 2,
            ),
          ],
          rowKey: (item) => item.id!,
          rowLabel: (item) =>
              '${item.name}, ${itemTypeLabel(item.type)}, '
              '${formatPoints(item.pointsCost)} puntos, '
              '${item.active ? 'activo' : 'apagado'}',
          onRetry: () => ref.invalidate(adminRewardItemsProvider),
          onPage: (_) {},
          onRowTap: (item) => _open(context, item: item, canManage: canManage),
          emptyText:
              'Todavía no hay premios: crea el primero con "Nuevo premio".',
        ),
      ],
    );
  }
}

/// El nombre de cada tipo de premio en el panel.
String itemTypeLabel(RewardItemType type) => switch (type) {
  RewardItemType.discountFixed => 'Descuento fijo',
  RewardItemType.discountPercent => 'Descuento por porcentaje',
  RewardItemType.freeProduct => 'Producto gratis',
  RewardItemType.inStorePrize => 'Premio en tienda',
};
