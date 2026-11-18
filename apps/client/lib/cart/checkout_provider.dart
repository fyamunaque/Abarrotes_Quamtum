import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/api_client.dart';
import '../orders/fulfillment.dart';
import '../orders/order.dart';
import '../session/session_provider.dart';
import 'cart_provider.dart';
import 'cart_quote_provider.dart';
import 'cart_voucher_provider.dart';

/// Cómo se confirma el pedido del carrito: el tipo de entrega elegido, si se
/// está enviando y el error del último intento.
class Checkout {
  const Checkout({
    this.fulfillmentType = FulfillmentType.delivery,
    this.busy = false,
    this.error,
  });

  final FulfillmentType fulfillmentType;
  final bool busy;

  /// Por qué falló el último intento (null: nada que mostrar). La pantalla
  /// lo muestra con su mensaje.
  final Object? error;
}

/// A domicilio sin ninguna dirección guardada: lo mismo que respondería el
/// servidor (400), sin llamarlo.
const missingDeliveryAddress = ApiFailure(
  'Agrega una dirección de entrega',
  status: 400,
);

/// El checkout del carrito. Lo comparten el formulario y la barra fija del
/// teléfono, así los dos muestran lo mismo. Al salir del carrito se olvida.
final checkoutProvider =
    NotifierProvider.autoDispose<CheckoutNotifier, Checkout>(
      CheckoutNotifier.new,
    );

class CheckoutNotifier extends Notifier<Checkout> {
  @override
  Checkout build() => const Checkout();

  /// Cambia el tipo de entrega (y borra el error anterior). Mientras se
  /// envía, no.
  void choose(FulfillmentType type) {
    if (state.busy) return;
    state = Checkout(fulfillmentType: type);
  }

  /// Muestra [error] sin hacer el pedido (p. ej. a domicilio sin dirección:
  /// [missingDeliveryAddress]).
  void fail(Object error) {
    if (state.busy) return;
    state = Checkout(fulfillmentType: state.fulfillmentType, error: error);
  }

  /// Hace el pedido ([CartNotifier.placeOrder]) con el tipo elegido; a
  /// domicilio, a la dirección guardada [addressId]. Devuelve el pedido, o
  /// null si ya se estaba enviando o si falló (el error queda en
  /// [Checkout.error]).
  Future<Order?> confirm({String? addressId}) async {
    if (state.busy) return null;
    final type = state.fulfillmentType;
    state = Checkout(fulfillmentType: type, busy: true);
    // La que muestra el carrito, si es la de cómo está ahora.
    final quote = shownQuote(
      ref.read(cartProvider),
      ref.read(cartQuoteProvider),
      ref.read(sessionProvider),
    );
    // El vale elegido, salvo que la cotización diga que no sirve (el aviso
    // ya lo explica): entonces se pide sin él. Sin cotización, decide el
    // servidor.
    final chosen = ref.read(cartVoucherProvider);
    final voucherId = quote == null || quote.voucher?.id == chosen
        ? chosen
        : null;
    try {
      final order = await ref
          .read(cartProvider.notifier)
          .placeOrder(
            fulfillmentType: type,
            addressId: type == FulfillmentType.delivery ? addressId : null,
            quote: quote,
            voucherId: voucherId,
          );
      if (ref.mounted) state = Checkout(fulfillmentType: type);
      return order;
    } catch (error) {
      if (ref.mounted) {
        state = Checkout(fulfillmentType: type, error: error);
      }
      return null;
    }
  }
}
