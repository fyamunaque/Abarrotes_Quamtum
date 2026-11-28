import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/rewards.dart';
import '../../rewards/rewards_providers.dart';
import '../../theme/neils_theme.dart';
import '../../theme/palette.dart';
import '../shared/date_format.dart';
import '../shared/error_message.dart';

/// "Mis vales": los disponibles, con su código grande y cuándo vencen
/// ("Vence en 3 días" desde 3 días antes); después, los usados, vencidos y
/// anulados, apagados.
class MyVouchers extends ConsumerWidget {
  const MyVouchers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.palette.inkMuted);
    return switch (ref.watch(myVouchersProvider)) {
      AsyncData(:final value) when value.isEmpty => Text(
        'Todavía no tienes vales: canjea un premio y aparece aquí.',
        style: muted,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, voucher) in value.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            if (voucher.status == RewardVoucherStatus.available)
              _AvailableVoucher(voucher)
            else
              _PastVoucher(voucher),
          ],
        ],
      ),
      AsyncError(:final error) => Text(
        errorMessage(error, 'No se pudieron cargar tus vales.'),
        style: muted,
      ),
      _ => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
    };
  }
}

/// Cuándo vence un vale, como frase corta: "Vence hoy", "Vence mañana",
/// "Vence en 3 días" (hasta 3 días antes) o "Vence el 3 de marzo de 2027".
/// Cuenta días del calendario, en la hora del dispositivo.
String voucherExpiry(DateTime expiresAt, {DateTime? now}) {
  final today = DateUtils.dateOnly((now ?? DateTime.now()).toLocal());
  final day = DateUtils.dateOnly(expiresAt.toLocal());
  return switch (day.difference(today).inDays) {
    <= 0 => 'Vence hoy',
    1 => 'Vence mañana',
    final days && <= 3 => 'Vence en $days días',
    _ => 'Vence el ${formatLongDate(expiresAt)}',
  };
}

/// Un vale disponible, sobre el panel cálido: el nombre, el código grande
/// para mostrarlo en la tienda o usarlo en el carrito, y cuándo vence.
class _AvailableVoucher extends StatelessWidget {
  const _AvailableVoucher(this.voucher);

  final RewardVoucher voucher;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(voucher.name, style: text.titleSmall),
            const SizedBox(height: 6),
            Text(
              voucher.code,
              semanticsLabel: 'Código ${voucher.code.split('').join(' ')}',
              style: NeilsText.price(
                fontSize: 26,
                color: palette.ink,
              ).copyWith(letterSpacing: 2),
            ),
            const SizedBox(height: 6),
            Text(voucherExpiry(voucher.expiresAt), style: muted),
            const SizedBox(height: 2),
            Text(
              voucher.type == RewardItemType.inStorePrize
                  ? 'Muestra el código en la tienda para recibirlo.'
                  : 'Úsalo en el carrito, con "Usar un vale".',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Un vale que ya no se usa: el nombre y si se usó, venció o se anuló.
class _PastVoucher extends StatelessWidget {
  const _PastVoucher(this.voucher);

  final RewardVoucher voucher;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            voucher.name,
            style: text.bodyLarge?.copyWith(color: palette.inkMuted),
          ),
        ),
        const SizedBox(width: 12),
        Text(switch (voucher.status) {
          RewardVoucherStatus.used => 'Usado',
          RewardVoucherStatus.expired => 'Venció',
          RewardVoucherStatus.cancelled => 'Anulado',
          RewardVoucherStatus.available => '',
        }, style: text.labelLarge?.copyWith(color: palette.inkMuted)),
      ],
    );
  }
}
