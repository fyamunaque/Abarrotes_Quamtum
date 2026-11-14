import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/cart_voucher_provider.dart';
import '../../common/money.dart';
import '../../orders/quote.dart';
import '../shared/date_format.dart';

/// "Usar un vale" (o "Cambiar de vale", con uno elegido): abre la lista de
/// los vales que sirven para el carrito ([Quote.vouchers]). Sin vales que
/// sirvan y sin uno elegido, no se muestra.
class VoucherButton extends ConsumerWidget {
  const VoucherButton({super.key, required this.quote});

  /// La cotización que muestra el carrito (null mientras llega).
  final Quote? quote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(cartVoucherProvider);
    final offers = quote?.vouchers ?? const <VoucherOffer>[];
    if (offers.isEmpty && chosen == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => _VoucherSheet(offers: offers),
        ),
        icon: const Icon(Icons.redeem_outlined),
        label: Text(chosen == null ? 'Usar un vale' : 'Cambiar de vale'),
      ),
    );
  }
}

/// La lista de vales para elegir uno, o "No usar un vale".
class _VoucherSheet extends ConsumerWidget {
  const _VoucherSheet({required this.offers});

  final List<VoucherOffer> offers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(cartVoucherProvider);
    void choose(String? id) {
      ref.read(cartVoucherProvider.notifier).choose(id);
      Navigator.pop(context);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Tus vales',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (offers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text('Ninguno de tus vales sirve para este carrito.'),
              ),
            for (final offer in offers)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(
                  offer.id == chosen
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(offer.name),
                subtitle: Text(_details(offer)),
                onTap: () => choose(offer.id),
              ),
            if (chosen != null)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(Icons.close),
                title: const Text('No usar un vale'),
                onTap: () => choose(null),
              ),
          ],
        ),
      ),
    );
  }

  /// "Vence el 3 de marzo de 2027 · Compra mínima S/ 50.00".
  static String _details(VoucherOffer offer) => [
    'Vence el ${formatLongDate(offer.expiresAt)}',
    if (offer.minPurchaseCents case final min?)
      'Compra mínima ${formatSoles(min)}',
  ].join(' · ');
}
