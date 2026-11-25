import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/orders/admin_order.dart';
import '../../../admin/orders/admin_orders_providers.dart';
import '../../../common/money.dart';
import '../../../orders/order.dart';
import '../../../orders/order_status.dart';
import '../../../theme/palette.dart';
import '../../orders/delivery_fee_history.dart';
import '../../shared/date_format.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';

/// En qué va el envío de un pedido, para la lista del panel: "Envío por
/// calcular", "Esperando al cliente hace 25 min", "El cliente propone S/
/// 5.00" o "Envío S/ 6.20". Null si no tiene envío por acordar (recojo, los
/// de antes) o está cancelado.
String? deliveryFeeLabel(Order order, DateTime now) {
  if (order.status == OrderStatus.cancelled) return null;
  return switch (order.deliveryFeeStatus) {
    DeliveryFeeStatus.notNeeded => null,
    DeliveryFeeStatus.toQuote => 'Envío por calcular',
    DeliveryFeeStatus.waitingCustomer => switch (order.lastStoreOffer) {
      final offer? =>
        'Esperando al cliente ${formatElapsed(offer.createdAt, now)}',
      null => 'Esperando al cliente',
    },
    DeliveryFeeStatus.customerCountered => switch (order.lastOffer) {
      final offer? => 'El cliente propone ${formatSoles(offer.amountCents)}',
      null => 'El cliente propone otro monto',
    },
    DeliveryFeeStatus.accepted =>
      'Envío ${formatSoles(order.deliveryFeeCents)}',
  };
}

/// El envío en el detalle de un pedido del panel: en qué va, la distancia y
/// la sugerencia ("A 3.2 km · sugerido S/ 6.20"), y el historial. Con
/// [canUpdate] y mientras no está acordado: "Costo del envío (S/)" (empieza
/// con la sugerencia) con "Enviar al cliente" y, ante una contrapropuesta,
/// "Aceptar S/ 5.00".
class AdminDeliveryFeeSection extends ConsumerStatefulWidget {
  const AdminDeliveryFeeSection({
    super.key,
    required this.order,
    required this.filter,
    required this.canUpdate,
  });

  final AdminOrder order;

  /// El filtro de la tabla de donde se abrió (el argumento de su provider).
  final AdminOrdersFilter filter;

  /// Con `orders.updateStatus`: proponer y aceptar.
  final bool canUpdate;

  /// Si el pedido tiene envío para mostrar.
  static bool showsFor(Order order) =>
      order.deliveryFeeStatus != DeliveryFeeStatus.notNeeded;

  /// El costo que se puede proponer: de S/ 0 a S/ 200.
  static const maxCents = 20000;

  @override
  ConsumerState<AdminDeliveryFeeSection> createState() =>
      _AdminDeliveryFeeSectionState();
}

class _AdminDeliveryFeeSectionState
    extends ConsumerState<AdminDeliveryFeeSection> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: switch (widget.order.order) {
      Order(
        deliveryFeeStatus: DeliveryFeeStatus.toQuote,
        deliveryFeeEstimateCents: final estimate?,
      ) =>
        formatSolesInput(estimate),
      _ => '',
    },
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  AdminOrdersNotifier get _orders =>
      ref.read(adminOrdersProvider(widget.filter).notifier);

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      _amount.clear();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo responder el envío.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _propose() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cents = parseSolesInput(_amount.text.trim())!;
    _run(() => _orders.proposeDeliveryFee(widget.order, cents));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order.order;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: context.palette.inkMuted,
    );
    final open =
        order.status != OrderStatus.cancelled &&
        order.deliveryFeeStatus != DeliveryFeeStatus.accepted;
    final countered =
        order.deliveryFeeStatus == DeliveryFeeStatus.customerCountered;
    final suggestion = [
      if (order.deliveryDistanceKm case final km?)
        'A ${km.toStringAsFixed(1)} km',
      if (order.deliveryFeeEstimateCents case final estimate?)
        'sugerido ${formatSoles(estimate)}',
    ].join(' · ');
    final label = deliveryFeeLabel(order, DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Envío', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        if (label != null) Text(label),
        if (suggestion.isNotEmpty) Text(suggestion, style: muted),
        if (widget.canUpdate && open) ...[
          const SizedBox(height: 12),
          if (_error case final error?) ...[
            FormError(error),
            const SizedBox(height: 8),
          ],
          if (countered && order.lastOffer != null) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(() => _orders.acceptCounter(widget.order)),
                child: Text(
                  'Aceptar ${formatSoles(order.lastOffer!.amountCents)}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('O propón otro costo:', style: muted),
            const SizedBox(height: 8),
          ],
          Form(
            key: _formKey,
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _amount,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Costo del envío (S/)',
                    ),
                    validator: (value) {
                      final cents = parseSolesInput(value?.trim() ?? '');
                      return cents == null ||
                              cents > AdminDeliveryFeeSection.maxCents
                          ? 'Escribe un monto entre ${formatSoles(0)} y '
                                '${formatSoles(AdminDeliveryFeeSection.maxCents)}.'
                          : null;
                    },
                    onFieldSubmitted: (_) => _propose(),
                  ),
                ),
                // Ante una contrapropuesta, lo principal es aceptarla.
                if (countered)
                  OutlinedButton(
                    onPressed: _busy ? null : _propose,
                    child: const Text('Enviar al cliente'),
                  )
                else
                  FilledButton(
                    onPressed: _busy ? null : _propose,
                    child: const Text('Enviar al cliente'),
                  ),
              ],
            ),
          ),
        ],
        if (order.deliveryFeeOffers.isNotEmpty) ...[
          const SizedBox(height: 12),
          DeliveryFeeHistory(order.deliveryFeeOffers, forCustomer: false),
        ],
      ],
    );
  }
}
