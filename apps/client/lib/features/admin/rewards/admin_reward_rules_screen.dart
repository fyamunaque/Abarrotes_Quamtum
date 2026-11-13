import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../common/money.dart';
import '../../../common/page_list.dart';
import '../../../router/routes.dart';
import '../../../session/session_provider.dart';
import '../../../session/staff_permission.dart';
import '../../rewards/points_format.dart';
import '../shared/admin_page.dart';
import '../shared/admin_table.dart';
import '../shared/panel_note.dart';
import '../shared/panel_tabs.dart';
import '../shared/refresh_button.dart';
import 'reward_rule_form.dart';
import 'rewards_tabs.dart';

/// Recompensas › Reglas: qué da puntos. Cada regla con su tipo, lo que da y
/// si está activa; con `rewards.manage`, crearlas, editarlas, apagarlas y
/// borrar las que nunca dieron puntos.
class AdminRewardRulesScreen extends ConsumerWidget {
  const AdminRewardRulesScreen({super.key});

  Future<void> _open(
    BuildContext context, {
    AdminRewardRule? rule,
    required bool canManage,
  }) => showAdminForm<void>(
    context,
    title: rule == null ? 'Nueva regla' : rule.name,
    builder: (_) => RewardRuleForm(rule: rule, canManage: canManage),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref
        .watch(permissionsProvider)
        .contains(StaffPermission.rewardsManage);
    final rules = ref.watch(adminRewardRulesProvider);
    return AdminPage(
      title: 'Recompensas',
      actions: [
        RefreshButton(
          onRefresh: () => ref.refresh(adminRewardRulesProvider.future),
        ),
        if (canManage)
          FilledButton.icon(
            onPressed: () => _open(context, canManage: true),
            icon: const Icon(Icons.add),
            label: const Text('Nueva regla'),
          ),
      ],
      children: [
        const PanelTabs(tabs: rewardsTabs, current: Routes.adminRewardRules),
        const SizedBox(height: 16),
        PanelNote(
          'Los puntos de compra se dan al entregarse el pedido, sobre lo '
          'pagado. Si hay varias reglas de compra, se suman; una campaña '
          'multiplica.'
          '${canManage ? '' : ' Tu rol puede ver las reglas, pero no '
                    'cambiarlas.'}',
        ),
        const SizedBox(height: 16),
        AdminTable<AdminRewardRule>(
          value: rules.whenData(
            (list) => PageList(list, total: list.length, pageSize: 1000),
          ),
          columns: [
            AdminColumn('Regla', (rule) => Text(rule.name), flex: 4),
            AdminColumn(
              'Tipo',
              (rule) => Text(ruleTypeLabel(rule.type)),
              flex: 2,
            ),
            AdminColumn('Da', (rule) => Text(describeRule(rule)), flex: 4),
            AdminColumn(
              'Estado',
              (rule) => Text(rule.active ? 'Activa' : 'Apagada'),
              flex: 2,
            ),
          ],
          rowKey: (rule) => rule.id!,
          rowLabel: (rule) =>
              '${rule.name}, ${ruleTypeLabel(rule.type)}, '
              '${rule.active ? 'activa' : 'apagada'}',
          onRetry: () => ref.invalidate(adminRewardRulesProvider),
          onPage: (_) {},
          onRowTap: (rule) => _open(context, rule: rule, canManage: canManage),
          emptyText:
              'Todavía no hay reglas: sin ellas, nadie gana puntos. Crea la '
              'primera con "Nueva regla".',
        ),
      ],
    );
  }
}

/// El nombre de cada tipo de regla en el panel.
String ruleTypeLabel(RewardRuleType type) => switch (type) {
  RewardRuleType.purchase => 'Compra',
  RewardRuleType.productBonus => 'Extra por producto',
  RewardRuleType.categoryBonus => 'Extra por categoría',
  RewardRuleType.campaign => 'Campaña',
  RewardRuleType.milestone => 'Hito de la cuenta',
  RewardRuleType.referral => 'Referidos',
};

/// El nombre de cada hito.
String milestoneLabel(RewardMilestone milestone) => switch (milestone) {
  RewardMilestone.signup => 'Crear la cuenta',
  RewardMilestone.profileComplete => 'Completar la cuenta',
  RewardMilestone.firstOrder => 'Primer pedido',
};

/// Lo que da [rule], en una línea: "10 puntos por cada S/ 100.00".
String describeRule(AdminRewardRule rule) {
  String perAmount() =>
      '${rule.pointsPerStep} puntos por cada '
      '${formatSoles(rule.stepCents ?? 0)}';
  String bonus(String what) => rule.pointsPerUnit != null
      ? '+${rule.pointsPerUnit} por unidad de $what'
      : '+${perAmount()} de $what';
  return switch (rule.type) {
    RewardRuleType.purchase => [
      perAmount(),
      if (rule.minPurchaseCents case final min?) 'desde ${formatSoles(min)}',
    ].join(', '),
    RewardRuleType.productBonus => bonus(rule.productName ?? 'un producto'),
    RewardRuleType.categoryBonus => bonus(rule.categoryName ?? 'una categoría'),
    RewardRuleType.campaign =>
      '×${formatMultiplier((rule.multiplierPercent ?? 100) / 100)} en las '
          'compras',
    RewardRuleType.milestone =>
      '${rule.points} puntos por '
          '${milestoneLabel(rule.milestone ?? RewardMilestone.signup).toLowerCase()}',
    RewardRuleType.referral =>
      '${rule.inviterPoints ?? 0} a quien invita, '
          '${rule.inviteePoints ?? 0} al invitado',
  };
}
