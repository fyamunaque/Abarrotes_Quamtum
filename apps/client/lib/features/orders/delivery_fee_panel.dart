import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/money.dart';
import '../../orders/order.dart';
import '../../orders/order_filter.dart';
import '../../orders/order_repository.dart';
import '../../orders/order_status.dart';
import '../../orders/orders_providers.dart';
import '../../theme/palette.dart';
import '../shared/error_message.dart';
import '../shared/info_line.dart';
import 'delivery_fee_history.dart';

/// El envío de un pedido a domicilio en Mis pedidos, según en qué está: "La
/// tienda está calculando tu envío"; con la propuesta de la tienda, "Envío:
/// S/ 6.20 — responde para seguir" con **Aceptar**, **Negociar** (mientras le
/// queden propuestas), **Recoger en tienda** y **Cancelar pedido** (estos dos
/// piden confirmar); "Esperando a la tienda" con Recoger y Cancelar; ya
/// acordado, "Envío: S/ 5.00". Debajo, el historial de propuestas.
///
/// Las respuestas van por [MyOrdersNotifier] de [filter]: el pedido se
/// actualiza en su lugar de la lista.
class DeliveryFeePanel extends ConsumerStatefulWidget {
  const DeliveryFeePanel(this.order, {super.key, required this.filter});

  final Order order;
  final MyOrdersFilter filter;

  /// Si el pedido lo muestra: a domicilio, con el envío por acordar o ya
  /// acordado, y sin cancelar.
  static bool showsFor(Order order) =>
      order.deliveryFeeStatus != DeliveryFeeStatus.notNeeded &&
      order.status != OrderStatus.cancelled;

  @override
  ConsumerState<DeliveryFeePanel> createState() => _DeliveryFeePanelState();
}

class _DeliveryFeePanelState extends ConsumerState<DeliveryFeePanel> {
  bool _busy = false;

  MyOrdersNotifier get _orders =>
      ref.read(myOrdersProvider(widget.filter).notifier);

  /// Manda una respuesta; si falla, lo dice en un aviso.
  Future<void> _send(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                errorMessage(error, 'No se pudo responder el envío.'),
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _counter() async {
    final offer = widget.order.lastStoreOffer;
    if (offer == null) return;
    final proposal = await showDialog<_Proposal>(
      context: context,
      builder: (_) => _CounterDialog(storeCents: offer.amountCents),
    );
    if (proposal == null) return;
    await _send(
      () => _orders.counterDeliveryFee(
        widget.order,
        amountCents: proposal.amountCents,
        comment: proposal.comment,
      ),
    );
  }

  Future<void> _reject(DeliveryFeeRejection then) async {
    final order = widget.order;
    final (title, body, action) = switch (then) {
      DeliveryFeeRejection.cancel => (
        switch (order.number) {
          final number? => '¿Cancelar el pedido N.º $number?',
          null => '¿Cancelar el pedido?',
        },
        'Si no aceptas el envío, el pedido se cancela.',
        'Cancelar pedido',
      ),
      DeliveryFeeRejection.pickup => (
        '¿Recoger en tienda?',
        'El pedido pasa a recojo en tienda, sin envío. Cuando la tienda lo '
            'confirme, te damos tu código para mostrar en caja.',
        'Recoger en tienda',
      ),
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _send(() => _orders.rejectDeliveryFee(order, then));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (!DeliveryFeePanel.showsFor(order)) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: context.palette.inkMuted);
    final fee = order.lastStoreOffer?.amountCents ?? order.deliveryFeeCents;
    final left = order.counterOffersLeft;

    final reject = [
      TextButton(
        onPressed: _busy ? null : () => _reject(DeliveryFeeRejection.pickup),
        child: const Text('Recoger en tienda'),
      ),
      TextButton(
        onPressed: _busy ? null : () => _reject(DeliveryFeeRejection.cancel),
        child: const Text('Cancelar pedido'),
      ),
    ];
    final content = switch (order.deliveryFeeStatus) {
      DeliveryFeeStatus.toQuote => [
        const InfoLine(
          icon: Icons.local_shipping_outlined,
          text: 'La tienda está calculando tu envío',
        ),
        if (order.deliveryFeeEstimateCents case final estimate?)
          Text('Estimado al pedir: ${_amount(estimate)}', style: muted),
      ],
      DeliveryFeeStatus.waitingCustomer => [
        Text(
          'Envío: ${_amount(fee)} — responde para seguir',
          style: text.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _send(() => _orders.acceptDeliveryFee(order)),
              child: const Text('Aceptar'),
            ),
            if (left > 0)
              OutlinedButton(
                onPressed: _busy ? null : _counter,
                child: const Text('Negociar'),
              ),
            ...reject,
          ],
        ),
        if (left > 0)
          Text(
            left == 1 ? 'Te queda 1 propuesta' : 'Te quedan $left propuestas',
            style: muted,
          ),
      ],
      DeliveryFeeStatus.customerCountered => [
        const InfoLine(
          icon: Icons.hourglass_empty,
          text: 'Esperando a la tienda',
        ),
        Wrap(spacing: 8, runSpacing: 4, children: reject),
      ],
      DeliveryFeeStatus.accepted => [
        InfoLine(
          icon: Icons.local_shipping_outlined,
          text: 'Envío: ${_amount(order.deliveryFeeCents)}',
        ),
      ],
      DeliveryFeeStatus.notNeeded => const <Widget>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...content,
        if (order.deliveryFeeOffers.isNotEmpty) ...[
          const SizedBox(height: 12),
          DeliveryFeeHistory(order.deliveryFeeOffers, forCustomer: true),
        ],
      ],
    );
  }

  /// Un costo de envío: "Gratis" si es 0.
  static String _amount(int cents) =>
      cents == 0 ? 'Gratis' : formatSoles(cents);
}

typedef _Proposal = ({int amountCents, String? comment});

/// "Negociar": el monto (menos que la propuesta de la tienda) y un
/// comentario opcional de hasta 140 caracteres.
class _CounterDialog extends StatefulWidget {
  const _CounterDialog({required this.storeCents});

  final int storeCents;

  @override
  State<_CounterDialog> createState() => _CounterDialogState();
}

class _CounterDialogState extends State<_CounterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _comment = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final comment = _comment.text.trim();
    Navigator.of(context).pop<_Proposal>((
      amountCents: parseSolesInput(_amount.text.trim())!,
      comment: comment.isEmpty ? null : comment,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Negociar el envío'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'La tienda propone ${formatSoles(widget.storeCents)}. Propón '
                'un monto menor; la tienda lo acepta o te contesta.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Tu propuesta (S/)',
                ),
                validator: (value) {
                  final cents = parseSolesInput(value?.trim() ?? '');
                  if (cents == null) return 'Escribe un monto, p. ej. 5.00.';
                  if (cents >= widget.storeCents) {
                    return 'Tiene que ser menos que '
                        '${formatSoles(widget.storeCents)}.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _comment,
                maxLength: 140,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Comentario (opcional)',
                  hintText: 'Vivo a 5 cuadras',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Enviar propuesta')),
      ],
    );
  }
}
