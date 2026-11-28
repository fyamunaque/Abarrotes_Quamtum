import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../rewards/rewards.dart';
import '../../../theme/palette.dart';
import '../../shared/error_message.dart';
import 'admin_deliver_voucher_screen.dart';

/// Los vales de un cliente en su ficha del panel: el premio, el código y el
/// estado. Con [canManage], "Anular vale" en los disponibles: pide el motivo
/// y los puntos vuelven.
class CustomerVouchers extends ConsumerWidget {
  const CustomerVouchers({
    super.key,
    required this.userId,
    required this.vouchers,
    required this.canManage,
  });

  final String userId;
  final List<AdminRewardVoucher> vouchers;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: palette.inkMuted);
    if (vouchers.isEmpty) {
      return Text(
        'Todavía no canjeó premios.',
        style: text.bodyMedium?.copyWith(color: palette.inkMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final voucher in vouchers)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(voucher.name, style: text.titleSmall),
                      Text(voucher.code, style: text.bodyMedium),
                      Text(voucherStatusLabel(voucher), style: muted),
                    ],
                  ),
                ),
                if (canManage &&
                    voucher.status == RewardVoucherStatus.available)
                  TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _CancelVoucherDialog(
                        userId: userId,
                        voucher: voucher,
                      ),
                    ),
                    child: const Text('Anular vale'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Anular vale": el motivo (de 5 a 200 caracteres) y "Anular".
class _CancelVoucherDialog extends ConsumerStatefulWidget {
  const _CancelVoucherDialog({required this.userId, required this.voucher});

  final String userId;
  final AdminRewardVoucher voucher;

  @override
  ConsumerState<_CancelVoucherDialog> createState() =>
      _CancelVoucherDialogState();
}

class _CancelVoucherDialogState extends ConsumerState<_CancelVoucherDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(adminRewardsRepositoryProvider)
          .cancelVoucher(widget.voucher.id, reason: _reason.text.trim());
      ref.invalidate(adminRewardCustomerProvider(widget.userId));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo anular el vale.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucher = widget.voucher;
    return AlertDialog(
      title: Text('¿Anular ${voucher.name}?'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sus ${voucher.pointsSpent} puntos vuelven al cliente y el vale '
              '${voucher.code} ya no se puede usar.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reason,
              enabled: !_busy,
              decoration: const InputDecoration(labelText: 'Motivo'),
              maxLength: 200,
              validator: (value) => (value?.trim().length ?? 0) < 5
                  ? 'Escribe el motivo (al menos 5 caracteres).'
                  : null,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: const Text('Anular'),
        ),
      ],
    );
  }
}
