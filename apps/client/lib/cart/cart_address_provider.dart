import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../addresses/address.dart';
import '../session/session.dart';
import '../session/session_provider.dart';

/// La dirección guardada elegida para el carrito con "Cambiar" (su id), o
/// null: entonces va a la principal ([cartAddressOf]). Se olvida al cambiar
/// de cuenta y después de pedir.
final cartAddressProvider = NotifierProvider<CartAddressNotifier, String?>(
  CartAddressNotifier.new,
);

class CartAddressNotifier extends Notifier<String?> {
  @override
  String? build() {
    // Con otra cuenta (o al salir), otras direcciones.
    ref.watch(
      sessionProvider.select(
        (session) => switch (session) {
          SignedIn(:final user) => user.email,
          _ => null,
        },
      ),
    );
    return null;
  }

  /// Elige la dirección [addressId]; con null, la principal.
  void choose(String? addressId) => state = addressId;
}

/// A cuál de [addresses] va el pedido: la elegida ([chosen]) si sigue
/// guardada; si no, la principal. Null sin direcciones.
CustomerAddress? cartAddressOf(
  List<CustomerAddress> addresses,
  String? chosen,
) {
  for (final address in addresses) {
    if (address.id == chosen) return address;
  }
  for (final address in addresses) {
    if (address.isDefault) return address;
  }
  return addresses.firstOrNull;
}
