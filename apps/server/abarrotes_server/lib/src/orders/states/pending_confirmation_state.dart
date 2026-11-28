import '../../generated/protocol.dart';
import 'order_state_handler.dart';

/// Recién creado: la tienda lo confirma o lo cancela. A domicilio con una
/// dirección guardada, se confirma recién con el envío aceptado.
class PendingConfirmationState extends OrderStateHandler {
  const PendingConfirmationState(super.flow);

  /// Mientras el envío está en uno de estos, falta que el cliente lo acepte.
  static const _feePending = {
    DeliveryFeeStatus.toQuote,
    DeliveryFeeStatus.waitingCustomer,
    DeliveryFeeStatus.customerCountered,
  };

  @override
  OrderStatus get status => OrderStatus.pendingConfirmation;

  @override
  String? exitProblem(
    Order order,
    OrderStatus next, {
    String? code,
    bool withoutCode = false,
  }) =>
      next == OrderStatus.confirmed &&
          _feePending.contains(order.deliveryFeeStatus)
      ? 'El cliente todavía no aceptó el envío'
      : null;
}
