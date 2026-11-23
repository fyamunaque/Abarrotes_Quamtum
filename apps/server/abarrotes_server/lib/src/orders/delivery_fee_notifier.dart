import '../generated/protocol.dart';

/// Avisa al cliente lo del envío de su pedido (p. ej. un push). orders solo
/// dice cuándo; cómo, lo decide la implementación que se arma en
/// `server.dart` (como [OrderStatusNotifier]).
abstract interface class DeliveryFeeNotifier {
  /// La tienda propuso [offer] para el envío de [order]. No espera ni lanza.
  void proposed(Order order, DeliveryFeeOffer offer);

  /// La tienda aceptó la contrapropuesta [offer] del cliente. No espera ni
  /// lanza.
  void counterAccepted(Order order, DeliveryFeeOffer offer);
}

/// No avisa a nadie.
class NoDeliveryFeeNotifier implements DeliveryFeeNotifier {
  const NoDeliveryFeeNotifier();

  @override
  void proposed(Order order, DeliveryFeeOffer offer) {}

  @override
  void counterAccepted(Order order, DeliveryFeeOffer offer) {}
}
