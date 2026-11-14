import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../router/routes.dart';
import '../../../session/session_provider.dart';
import '../../../session/staff_permission.dart';
import '../../../theme/palette.dart';
import '../../catalog/product_tile.dart';
import '../../rewards/points_format.dart';
import '../../rewards/reward_entries_list.dart';
import '../../shared/date_format.dart';
import '../../shared/error_message.dart';
import '../shared/admin_page.dart';
import '../shared/admin_table.dart';
import '../shared/refresh_button.dart';
import '../shared/search_field.dart';
import 'customer_vouchers.dart';
import 'points_adjust_form.dart';
import 'rewards_tabs.dart';

/// Recompensas › Clientes: buscar por nombre o correo y ver el saldo de
/// cada uno; al tocarlo, su código, sus movimientos y, con
/// `rewards.manage`, "Dar o quitar puntos".
class AdminRewardCustomersScreen extends ConsumerStatefulWidget {
  const AdminRewardCustomersScreen({super.key});

  @override
  ConsumerState<AdminRewardCustomersScreen> createState() =>
      _AdminRewardCustomersScreenState();
}

class _AdminRewardCustomersScreenState
    extends ConsumerState<AdminRewardCustomersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _filter = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Busca cuando se deja de escribir, no con cada letra.
  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (text.trim() == _filter) return;
      setState(() => _filter = text.trim());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    setState(() => _filter = '');
  }

  Future<void> _open(AdminRewardCustomer customer, bool canManage) async {
    await showAdminForm<void>(
      context,
      title: customer.name,
      builder: (_) =>
          CustomerRewardsSheet(userId: customer.userId, canManage: canManage),
    );
    // Si se movieron puntos, la tabla muestra el saldo nuevo.
    if (mounted) ref.invalidate(adminRewardCustomersProvider(_filter));
  }

  @override
  Widget build(BuildContext context) {
    final provider = adminRewardCustomersProvider(_filter);
    final canManage = ref
        .watch(permissionsProvider)
        .contains(StaffPermission.rewardsManage);
    return AdminPage(
      title: 'Recompensas',
      actions: [RefreshButton(onRefresh: ref.read(provider.notifier).refresh)],
      children: [
        const RewardsTabs(current: Routes.adminRewardCustomers),
        const SizedBox(height: 16),
        PanelSearchField(
          controller: _search,
          label: 'Buscar por nombre o correo',
          onChanged: _onSearch,
          onClear: _clearSearch,
        ),
        const SizedBox(height: 16),
        AdminTable<AdminRewardCustomer>(
          value: ref.watch(provider),
          columns: [
            AdminColumn(
              'Cliente',
              (customer) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name),
                  Text(
                    customer.email,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              flex: 4,
            ),
            AdminColumn(
              'Saldo',
              (customer) => Text(formatPoints(customer.balance)),
              numeric: true,
            ),
            AdminColumn(
              'Vence',
              (customer) => Text(switch (customer.expiresAt) {
                final at? => formatDate(context, at),
                null => '—',
              }),
            ),
          ],
          rowKey: (customer) => customer.userId,
          rowLabel: (customer) =>
              '${customer.name}, ${formatPoints(customer.balance)} puntos',
          onRetry: () => ref.invalidate(provider),
          onPage: ref.read(provider.notifier).goTo,
          onRowTap: (customer) => _open(customer, canManage),
          emptyText: 'Ningún cliente coincide con la búsqueda.',
        ),
      ],
    );
  }
}

/// Un cliente en el panel: su saldo, su código para invitar, sus últimos
/// movimientos y, con [canManage], "Dar o quitar puntos".
class CustomerRewardsSheet extends ConsumerStatefulWidget {
  const CustomerRewardsSheet({
    super.key,
    required this.userId,
    required this.canManage,
  });

  final String userId;
  final bool canManage;

  @override
  ConsumerState<CustomerRewardsSheet> createState() =>
      _CustomerRewardsSheetState();
}

class _CustomerRewardsSheetState extends ConsumerState<CustomerRewardsSheet> {
  bool _adjusting = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final customer = ref.watch(adminRewardCustomerProvider(widget.userId));
    return switch (customer) {
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            value.email,
            style: text.bodyMedium?.copyWith(color: palette.inkMuted),
          ),
          const SizedBox(height: 12),
          Text(
            '${formatPoints(value.balance)} puntos',
            style: text.headlineSmall,
          ),
          if (value.expiresAt case final at?)
            Text(
              'Vencen el ${formatLongDate(at)} si no tiene actividad.',
              style: text.bodySmall?.copyWith(color: palette.inkMuted),
            ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              const Text('Código para invitar:'),
              Text(value.referralCode, style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 16),
          if (_adjusting)
            PointsAdjustForm(
              userId: widget.userId,
              onDone: () => setState(() => _adjusting = false),
            )
          else if (widget.canManage)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _adjusting = true),
                icon: const Icon(Icons.tune_outlined),
                label: const Text('Dar o quitar puntos'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Vales', style: text.titleMedium),
          const SizedBox(height: 4),
          CustomerVouchers(
            userId: widget.userId,
            vouchers: value.vouchers,
            canManage: widget.canManage,
          ),
          const SizedBox(height: 16),
          Text('Últimos movimientos', style: text.titleMedium),
          const SizedBox(height: 8),
          if (value.entries.isEmpty)
            Text(
              'Todavía no tiene movimientos.',
              style: text.bodyMedium?.copyWith(color: palette.inkMuted),
            )
          else
            ProductRows(
              children: [
                for (final entry in value.entries) RewardEntryRow(entry),
              ],
            ),
        ],
      ),
      AsyncError(:final error) => Text(
        errorMessage(error, 'No se pudo cargar el cliente.'),
      ),
      _ => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
    };
  }
}
