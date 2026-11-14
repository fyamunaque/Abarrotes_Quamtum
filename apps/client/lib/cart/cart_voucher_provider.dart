import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session.dart';
import '../session/session_provider.dart';

/// El vale de recompensas elegido para el carrito (su id), o null. La
/// cotización lo aplica (o dice por qué no sirve) y el pedido lo manda. Se
/// olvida al cambiar de cuenta y después de pedir.
final cartVoucherProvider = NotifierProvider<CartVoucherNotifier, String?>(
  CartVoucherNotifier.new,
);

class CartVoucherNotifier extends Notifier<String?> {
  @override
  String? build() {
    // Con otra cuenta (o al salir), otros vales.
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

  /// Elige el vale [voucherId]; con null, ninguno.
  void choose(String? voucherId) => state = voucherId;
}
