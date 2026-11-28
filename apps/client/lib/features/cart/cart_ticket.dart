import 'package:flutter/material.dart';

import '../../common/money.dart';
import '../../theme/neils_theme.dart';
import '../../theme/palette.dart';

/// El envío en el ticket, a domicilio: el estimado (null si lo calcula la
/// tienda) y si la dirección queda fuera de la zona habitual.
typedef TicketDelivery = ({
  int? estimateCents,
  bool outsideZone,

  /// Mientras llega el envío de la dirección que se acaba de elegir.
  bool pending,
});

/// El resumen del carrito, como un ticket: sobre el panel cálido
/// ([NeilsPalette.surfaceAlt]) y con el borde de arriba perforado. Siempre
/// "Subtotal", "Total estimado" y la nota de que el precio final lo confirma
/// la tienda; "Descuentos" (las promociones) y el vale ("Vale: S/ 10
/// menos"), cada uno en su línea y solo si descuentan algo.
///
/// A domicilio ([delivery]), el envío: "Envío estimado" con el monto (o
/// "Gratis") y "Lo confirma la tienda."; sin estimado, "Envío: lo calcula la
/// tienda al recibir tu pedido"; fuera de la zona, el aviso. [totalCents] ya
/// suma el estimado.
class CartTicket extends StatelessWidget {
  const CartTicket({
    super.key,
    required this.subtotalCents,
    required this.discountCents,
    required this.totalCents,
    this.voucherName,
    this.voucherDiscountCents = 0,
    this.delivery,
  });

  /// Null con recojo en tienda: nada del envío.
  final TicketDelivery? delivery;

  final int subtotalCents;

  /// Lo que ahorran las promociones (sin el vale).
  final int discountCents;
  final int totalCents;

  /// El vale aplicado y lo que descuenta.
  final String? voucherName;
  final int voucherDiscountCents;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    Widget row(String label, String amount, {Color? color}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: text.bodyLarge)),
        const SizedBox(width: 12),
        Text(amount, style: text.bodyLarge?.copyWith(color: color)),
      ],
    );
    return ClipPath(
      clipper: const PerforatedEdgeClipper(),
      child: ColoredBox(
        color: palette.surfaceAlt,
        child: Padding(
          // Arriba, lugar para las perforaciones.
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row('Subtotal', formatSoles(subtotalCents)),
              if (discountCents > 0) ...[
                const SizedBox(height: 4),
                row(
                  'Descuentos',
                  '−${formatSoles(discountCents)}',
                  color: palette.positive,
                ),
              ],
              if (voucherName case final name?
                  when voucherDiscountCents > 0) ...[
                const SizedBox(height: 4),
                row(
                  'Vale: $name',
                  '−${formatSoles(voucherDiscountCents)}',
                  color: palette.positive,
                ),
              ],
              if (delivery case final delivery?) ...[
                const SizedBox(height: 4),
                ..._delivery(delivery, row, text, palette),
              ],
              const SizedBox(height: 10),
              Divider(height: 1, color: palette.line),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Con el texto agrandado, "Total estimado" baja de línea
                  // antes que el monto se salga de la pantalla.
                  Expanded(
                    child: Text('Total estimado', style: text.titleLarge),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatSoles(totalCents),
                    style: NeilsText.price(fontSize: 26),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'El precio final lo confirma la tienda al hacer el pedido.',
                style: text.bodySmall?.copyWith(color: palette.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Las líneas del envío del ticket.
List<Widget> _delivery(
  TicketDelivery delivery,
  Widget Function(String label, String amount, {Color? color}) row,
  TextTheme text,
  NeilsPalette palette,
) {
  final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
  if (delivery.pending) {
    return [Text('Calculando el envío…', style: muted)];
  }
  if (delivery.outsideZone) {
    return [
      Text(
        'Estás fuera de nuestra zona habitual: la tienda te dirá si llega y '
        'cuánto cuesta',
        style: muted,
      ),
    ];
  }
  return switch (delivery.estimateCents) {
    final estimate? => [
      row('Envío estimado', estimate == 0 ? 'Gratis' : formatSoles(estimate)),
      Text(
        'Lo confirma la tienda.',
        style: text.bodySmall?.copyWith(color: palette.inkMuted),
      ),
    ],
    null => [
      Text('Envío: lo calcula la tienda al recibir tu pedido', style: muted),
    ],
  };
}

/// Un rectángulo con el borde de arriba perforado: medios círculos de
/// [radius] cada [pitch] px, como el corte de un ticket.
class PerforatedEdgeClipper extends CustomClipper<Path> {
  const PerforatedEdgeClipper({this.radius = 5, this.pitch = 16});

  final double radius;
  final double pitch;

  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 0);
    // Los agujeros, repartidos parejo a lo ancho.
    final holes = (size.width / pitch).floor().clamp(1, 1000);
    final step = size.width / holes;
    for (var i = 0; i < holes; i++) {
      final center = step * i + step / 2;
      path
        ..lineTo(center - radius, 0)
        ..arcToPoint(
          Offset(center + radius, 0),
          radius: Radius.circular(radius),
          clockwise: false,
        );
    }
    return path
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(PerforatedEdgeClipper oldClipper) =>
      oldClipper.radius != radius || oldClipper.pitch != pitch;
}
