// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../generated/protocol.dart';

/// Una línea de un pedido, con lo que las recompensas necesitan para
/// calcular sus puntos: de qué producto y categoría es, cuánto se llevó, lo
/// que se cobró por ella y si es un regalo (los regalos no dan puntos).
typedef PointsLine = ({
  UuidValue productId,
  UuidValue categoryId,
  int quantity,
  int lineTotalCents,
  bool isGift,
});

/// Lo que los pedidos le avisan a las recompensas. La implementa `rewards`
/// (`RewardsOrderEvents`) y llega a `OrdersService` por constructor, así
/// pedidos no sabe de puntos ni de reglas.
abstract interface class OrderEvents {
  /// Los puntos que daría el carrito si se pidiera ahora (la cotización):
  /// 0 sin cuenta o con las recompensas apagadas.
  Future<int> estimatePoints(
    Session session, {
    required UuidValue? customerId,
    required List<PointsLine> lines,
    required int totalCents,
    required DateTime placedAt,
  });

  /// Dentro de la transacción del cambio a `delivered`: acredita los puntos
  /// de [order] y devuelve cuántos (0 si no da o si ya los había dado).
  Future<int> delivered(
    Session session,
    Order order,
    List<PointsLine> lines,
    Transaction transaction,
  );

  /// Dentro de la transacción del cambio a `cancelled`.
  Future<void> cancelled(
    Session session,
    Order order,
    Transaction transaction,
  );

  /// Ya guardado el cambio, sin esperar (el aviso push de los puntos).
  void announce(Order order);
}

/// Sin recompensas (p. ej. en los tests de pedidos que no las usan).
class NoOrderEvents implements OrderEvents {
  const NoOrderEvents();

  @override
  Future<int> estimatePoints(
    Session session, {
    required UuidValue? customerId,
    required List<PointsLine> lines,
    required int totalCents,
    required DateTime placedAt,
  }) async => 0;

  @override
  Future<int> delivered(
    Session session,
    Order order,
    List<PointsLine> lines,
    Transaction transaction,
  ) async => 0;

  @override
  Future<void> cancelled(
    Session session,
    Order order,
    Transaction transaction,
  ) async {}

  @override
  void announce(Order order) {}
}
