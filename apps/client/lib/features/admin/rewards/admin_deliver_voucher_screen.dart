import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../rewards/rewards.dart';
import '../../../router/routes.dart';
import '../../../theme/neils_theme.dart';
import '../../../theme/palette.dart';
import '../../rewards/points_format.dart';
import '../../shared/date_format.dart';
import '../../shared/error_message.dart';
import '../shared/admin_page.dart';
import '../shared/panel_note.dart';
import 'rewards_tabs.dart';

/// Recompensas › Entregar vale (`rewards.deliver`): el código que muestra
/// el cliente (sin importar espacios ni mayúsculas), el premio, el cliente y
/// su estado, y "Marcar entregado" si es un premio en tienda disponible.
class AdminDeliverVoucherScreen extends ConsumerStatefulWidget {
  const AdminDeliverVoucherScreen({super.key});

  @override
  ConsumerState<AdminDeliverVoucherScreen> createState() =>
      _AdminDeliverVoucherScreenState();
}

class _AdminDeliverVoucherScreenState
    extends ConsumerState<AdminDeliverVoucherScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  AdminRewardVoucher? _found;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _found = null;
    });
    try {
      final voucher = await ref
          .read(adminRewardsRepositoryProvider)
          .voucherByCode(_code.text);
      if (mounted) setState(() => _found = voucher);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo buscar el vale.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deliver(AdminRewardVoucher voucher) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final delivered = await ref
          .read(adminRewardsRepositoryProvider)
          .deliverVoucher(voucher.id);
      if (!mounted) return;
      setState(() => _found = delivered);
      messenger.showSnackBar(
        SnackBar(content: Text('Listo: se entregó ${delivered.name}.')),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo entregar el premio.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Recompensas',
      children: [
        const RewardsTabs(current: Routes.adminRewardDeliver),
        const SizedBox(height: 16),
        const PanelNote(
          'El cliente muestra el código de su vale en "Mis recompensas". Los '
          'vales de descuento o de producto gratis se usan en el carrito.',
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextFormField(
                  controller: _code,
                  enabled: !_busy,
                  decoration: const InputDecoration(
                    labelText: 'Código del vale',
                    hintText: 'K7M2XQ9P',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  onFieldSubmitted: (_) => _search(),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe el código.'
                      : null,
                ),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _search,
                icon: const Icon(Icons.search),
                label: const Text('Buscar'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_error case final error?)
          Text(
            error,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        if (_found case final voucher?)
          _VoucherCard(
            voucher,
            onDeliver: _busy ? null : () => _deliver(voucher),
          ),
      ],
    );
  }
}

/// El vale encontrado: el premio, el código, el cliente, el estado y, si se
/// puede, "Marcar entregado".
class _VoucherCard extends StatelessWidget {
  const _VoucherCard(this.voucher, {required this.onDeliver});

  final AdminRewardVoucher voucher;
  final VoidCallback? onDeliver;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(voucher.name, style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                voucher.code,
                style: NeilsText.price(
                  fontSize: 22,
                  color: palette.ink,
                ).copyWith(letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              if (voucher.customerName case final name?)
                Text(
                  [name, ?voucher.customerEmail].join(' · '),
                  style: text.bodyLarge,
                ),
              Text(
                '${formatPoints(voucher.pointsSpent)} puntos · '
                'vence el ${formatLongDate(voucher.expiresAt)}',
                style: muted,
              ),
              const SizedBox(height: 12),
              Text(
                voucherStatusLabel(voucher),
                style: text.titleSmall?.copyWith(
                  color: voucher.status == RewardVoucherStatus.available
                      ? palette.positive
                      : palette.inkMuted,
                ),
              ),
              if (voucher.type != RewardItemType.inStorePrize) ...[
                const SizedBox(height: 8),
                Text(
                  'Este vale se usa en un pedido: no se entrega en la tienda.',
                  style: muted,
                ),
              ],
              if (voucher.deliverable) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onDeliver,
                  icon: const Icon(Icons.check),
                  label: const Text('Marcar entregado'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// El estado de un vale, para el panel: "Disponible", "Entregado" (un
/// premio en tienda), "Usado en un pedido", "Venció" o "Anulado".
String voucherStatusLabel(AdminRewardVoucher voucher) =>
    switch (voucher.status) {
      RewardVoucherStatus.available => 'Disponible',
      RewardVoucherStatus.used
          when voucher.type == RewardItemType.inStorePrize =>
        'Entregado',
      RewardVoucherStatus.used => 'Usado en un pedido',
      RewardVoucherStatus.expired => 'Venció',
      RewardVoucherStatus.cancelled => 'Anulado',
    };
