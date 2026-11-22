/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Dónde está el costo de envío de un pedido (el envío acordado). El pedido
/// sigue por confirmar mientras no esté aceptado.
enum DeliveryFeeStatus implements _isc.SerializableModel {
  /// Recojo en tienda, los pedidos de antes y los de una app que manda la
  /// dirección en texto.
  notNeeded,

  /// A domicilio, recién hecho: la tienda tiene que poner el envío.
  toQuote,

  /// La tienda propuso un costo y espera al cliente.
  waitingCustomer,

  /// El cliente propuso otro monto y espera a la tienda.
  customerCountered,

  /// Uno aceptó la propuesta del otro.
  accepted;

  static DeliveryFeeStatus fromJson(String name) {
    switch (name) {
      case 'notNeeded':
        return DeliveryFeeStatus.notNeeded;
      case 'toQuote':
        return DeliveryFeeStatus.toQuote;
      case 'waitingCustomer':
        return DeliveryFeeStatus.waitingCustomer;
      case 'customerCountered':
        return DeliveryFeeStatus.customerCountered;
      case 'accepted':
        return DeliveryFeeStatus.accepted;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "DeliveryFeeStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
