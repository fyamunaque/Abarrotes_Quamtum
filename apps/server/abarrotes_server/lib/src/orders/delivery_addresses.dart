// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

/// La dirección de entrega de un pedido, como la copia el pedido: la calle y
/// el número, el detalle, la referencia, su nombre ("Casa", "Trabajo" o el
/// de una Otra) y la ubicación, si la tiene.
typedef DeliveryAddress = ({
  String line,
  String? details,
  String? reference,
  String label,
  double? latitude,
  double? longitude,
});

/// Las direcciones guardadas de los clientes, como las leen los pedidos. La
/// implementa `users` (`AddressBookDelivery`) y llega a `OrdersService` por
/// constructor, así pedidos no sabe de la libreta.
abstract interface class DeliveryAddresses {
  /// La dirección [addressId] de [customerId] o, sin id, su principal; null
  /// si no tiene direcciones. Si [addressId] no existe o no es suya, 400
  /// "Esa dirección ya no existe".
  Future<DeliveryAddress?> find(
    Session session, {
    required UuidValue customerId,
    UuidValue? addressId,
    Transaction? transaction,
  });
}

/// Sin libreta (p. ej. en los tests de pedidos que no la usan): ninguna.
class NoDeliveryAddresses implements DeliveryAddresses {
  const NoDeliveryAddresses();

  @override
  Future<DeliveryAddress?> find(
    Session session, {
    required UuidValue customerId,
    UuidValue? addressId,
    Transaction? transaction,
  }) async => null;
}
