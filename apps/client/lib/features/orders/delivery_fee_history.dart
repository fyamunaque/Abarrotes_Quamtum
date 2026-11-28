import 'package:flutter/material.dart';

import '../../common/money.dart';
import '../../orders/order.dart';
import '../../theme/palette.dart';

/// El ida y vuelta del envío de un pedido, en orden: "Tienda: S/ 6.20",
/// "Tú: S/ 5.00, “vivo a 5 cuadras”" (en el panel, [forCustomer] en false:
/// "Cliente: …"). Lo usan Mis pedidos y el detalle del pedido del panel.
class DeliveryFeeHistory extends StatelessWidget {
  const DeliveryFeeHistory(this.offers, {super.key, required this.forCustomer});

  final List<DeliveryFeeOffer> offers;

  /// Si lo ve el cliente (sus propuestas dicen "Tú") o el personal
  /// ("Cliente").
  final bool forCustomer;

  /// Una propuesta en palabras.
  static String describe(DeliveryFeeOffer offer, {required bool forCustomer}) {
    final who = !offer.fromCustomer
        ? 'Tienda'
        : forCustomer
        ? 'Tú'
        : 'Cliente';
    final amount = '$who: ${formatSoles(offer.amountCents)}';
    return switch (offer.comment?.trim()) {
      final comment? when comment.isNotEmpty => '$amount, “$comment”',
      _ => amount,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (offers.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final muted = context.palette.inkMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Propuestas del envío',
          style: text.labelLarge?.copyWith(color: muted),
        ),
        const SizedBox(height: 4),
        for (final offer in offers)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              describe(offer, forCustomer: forCustomer),
              style: text.bodyMedium,
            ),
          ),
      ],
    );
  }
}
