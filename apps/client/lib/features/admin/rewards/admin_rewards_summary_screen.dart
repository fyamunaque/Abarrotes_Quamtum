import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../router/routes.dart';
import '../../rewards/points_format.dart';
import '../../shared/error_message.dart';
import '../home/kpi_card.dart';
import '../shared/admin_page.dart';
import '../shared/refresh_button.dart';
import 'rewards_tabs.dart';

/// Recompensas, el resumen del mes de la tienda: los puntos que se dieron,
/// los canjeados, los vencidos y el neto de los ajustes del personal.
class AdminRewardsSummaryScreen extends ConsumerWidget {
  const AdminRewardsSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(adminRewardSummaryProvider);
    return AdminPage(
      title: 'Recompensas',
      actions: [
        RefreshButton(
          onRefresh: () => ref.refresh(adminRewardSummaryProvider.future),
        ),
      ],
      children: [
        const RewardsTabs(current: Routes.adminRewards),
        const SizedBox(height: 16),
        switch (summary) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final (icon, title, points, detail) in [
                    (
                      Icons.add_circle_outline,
                      'Puntos dados',
                      formatPoints(value.earned),
                      'Por pedidos, hitos y referidos',
                    ),
                    (
                      Icons.redeem_outlined,
                      'Canjeados',
                      formatPoints(value.redeemed),
                      'Gastados en premios',
                    ),
                    (
                      Icons.hourglass_bottom,
                      'Vencidos',
                      formatPoints(value.expired),
                      'Por inactividad',
                    ),
                    (
                      Icons.tune_outlined,
                      'Ajustes del personal',
                      signedPoints(value.adjusted),
                      'Dados menos quitados',
                    ),
                    (
                      Icons.confirmation_number_outlined,
                      'Vales disponibles',
                      formatPoints(value.availableVouchers),
                      'Canjeados y sin usar, hoy',
                    ),
                  ])
                    SizedBox(
                      width: 260,
                      child: KpiCard(
                        icon: icon,
                        title: title,
                        value: points,
                        detail: detail,
                      ),
                    ),
                ],
              ),
              if (value.topItems.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Los premios más canjeados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final (i, item) in value.topItems.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${i + 1}. ${item.name}: ${item.redeemed} '
                      '${item.redeemed == 1 ? 'canje' : 'canjes'}',
                    ),
                  ),
              ],
            ],
          ),
          AsyncError(:final error) => Text(
            errorMessage(error, 'No se pudo cargar el resumen.'),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: 12),
        Text(
          'Lo del mes en curso, en días de la tienda.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
