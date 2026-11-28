// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../generated/protocol.dart';

/// Un vale de recompensas que el cliente puede usar en un pedido: lo que
/// descuenta o el producto que regala.
typedef VoucherOffer = ({
  UuidValue id,
  String name,
  RewardItemType type,
  int? amountCents,
  int? percent,
  int? maxDiscountCents,
  int? minPurchaseCents,
  UuidValue? productId,
  int? quantity,
  DateTime expiresAt,
});

/// Los vales de recompensas en los pedidos. La implementa `rewards`
/// (`DbVoucherBenefits`) y llega a `OrdersService` por constructor, así
/// pedidos no sabe de puntos ni de canjes.
abstract interface class VoucherBenefits {
  /// Los vales disponibles de [customerId] que se usan en un pedido (sin los
  /// premios en tienda), el que vence antes primero. Sirvan o no para un
  /// carrito: eso lo decide quien cobra (`voucher_discount.dart`).
  Future<List<VoucherOffer>> availableFor(
    Session session,
    UuidValue customerId, {
    Transaction? transaction,
  });

  /// Dentro de la transacción del pedido [orderId]: bloquea el vale, revisa
  /// que sea de [customerId] y siga disponible, y lo marca usado. Si no
  /// sirve, 400 con el porqué ("Este vale venció").
  Future<VoucherOffer> use(
    Session session,
    UuidValue voucherId, {
    required UuidValue customerId,
    required UuidValue orderId,
    required Transaction transaction,
  });
}

/// Sin vales (p. ej. en los tests de pedidos que no los usan).
class NoVoucherBenefits implements VoucherBenefits {
  const NoVoucherBenefits();

  @override
  Future<List<VoucherOffer>> availableFor(
    Session session,
    UuidValue customerId, {
    Transaction? transaction,
  }) async => const [];

  @override
  Future<VoucherOffer> use(
    Session session,
    UuidValue voucherId, {
    required UuidValue customerId,
    required UuidValue orderId,
    required Transaction transaction,
  }) => throw const ApiException.badRequest('Ese vale no existe');
}
