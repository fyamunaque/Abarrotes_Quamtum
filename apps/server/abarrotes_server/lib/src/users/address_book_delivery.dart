// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../generated/protocol.dart';
import '../orders/delivery_addresses.dart';

/// Las direcciones guardadas para los pedidos (ver [DeliveryAddresses]).
class AddressBookDelivery implements DeliveryAddresses {
  const AddressBookDelivery();

  @override
  Future<DeliveryAddress?> find(
    Session session, {
    required UuidValue customerId,
    UuidValue? addressId,
    Transaction? transaction,
  }) async {
    final address = await CustomerAddress.db.findFirstRow(
      session,
      where: (address) => addressId == null
          ? address.userId.equals(customerId) & address.isDefault.equals(true)
          : address.userId.equals(customerId) & address.id.equals(addressId),
      transaction: transaction,
    );
    if (address == null) {
      // Una ajena se trata como una que no existe: no dice que existe.
      if (addressId != null) {
        throw const ApiException.badRequest('Esa dirección ya no existe');
      }
      return null;
    }
    return (
      line: address.line,
      details: address.details,
      reference: address.reference,
      label: addressLabel(address),
      latitude: address.latitude,
      longitude: address.longitude,
    );
  }
}

/// Cómo se nombra [address]: "Casa", "Trabajo" o el nombre de una Otra.
String addressLabel(CustomerAddress address) => switch (address.kind) {
  AddressKind.home => 'Casa',
  AddressKind.work => 'Trabajo',
  AddressKind.other => address.name ?? 'Otra',
};
