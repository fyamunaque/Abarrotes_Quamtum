// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/http_json.dart';
import '../common/money.dart';
import '../generated/protocol.dart';
import 'delivery_fee_notifier.dart';
import 'orders_service.dart';

/// Qué hace el cliente cuando no acepta el envío: cancelar el pedido o
/// pasarlo a recojo en tienda.
enum RejectThen { cancel, pickup }

/// El envío acordado de un pedido a domicilio: la tienda propone un costo,
/// el cliente lo acepta, propone uno menor (hasta [maxCounters] veces),
/// cancela o pasa a recojo, y la tienda acepta su propuesta o propone otra.
/// Cada propuesta queda en [DeliveryFeeOffer]. Todo pasa con la fila del
/// pedido bloqueada (FOR UPDATE): dos respuestas a la vez se ordenan ahí, y
/// la segunda se valida contra lo que dejó la primera.
class DeliveryFeeService {
  DeliveryFeeService({
    required this._orders,
    this._notifier = const NoDeliveryFeeNotifier(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final OrdersService _orders;
  final DeliveryFeeNotifier _notifier;
  final DateTime Function() _now;

  /// Cuántas contrapropuestas puede hacer el cliente en un pedido.
  static const maxCounters = 3;

  /// La tienda ([by]) propone [amountCents] para el envío del pedido
  /// [orderId]: reemplaza a la propuesta anterior y espera al cliente, que
  /// recibe el aviso.
  Future<Order> propose(
    Session session,
    User by,
    UuidValue orderId,
    int amountCents,
  ) async {
    late DeliveryFeeOffer offer;
    final order = await session.db.transaction((transaction) async {
      final order = await _orders.lockOrder(session, orderId, transaction);
      _storeMayQuote(order);
      final offers = await _offersOf(session, order, transaction);
      offer = await _insertOffer(
        session,
        transaction,
        DeliveryFeeOffer(
          orderId: order.id!,
          fromCustomer: false,
          amountCents: amountCents,
          staffUserId: by.id,
          createdAt: _nextAt(offers),
        ),
      );
      return _update(
        session,
        transaction,
        order.copyWith(
          deliveryFeeStatus: DeliveryFeeStatus.waitingCustomer,
          deliveryFeeCents: amountCents,
        ),
      );
    });
    _announce(session, () => _notifier.proposed(order, offer));
    return order;
  }

  /// La tienda ([by]) acepta la contrapropuesta [offerId] del cliente: el
  /// envío queda en ese monto, se suma al total y el cliente recibe el
  /// aviso.
  Future<Order> acceptCounter(
    Session session,
    User by,
    UuidValue orderId,
    UuidValue offerId,
  ) async {
    late DeliveryFeeOffer offer;
    final order = await session.db.transaction((transaction) async {
      final order = await _orders.lockOrder(session, orderId, transaction);
      _storeMayQuote(order);
      final last = (await _offersOf(session, order, transaction)).lastOrNull;
      if (order.deliveryFeeStatus != DeliveryFeeStatus.customerCountered ||
          last == null ||
          !last.fromCustomer) {
        throw const ApiException.conflict('El cliente no propuso otro monto');
      }
      if (last.id != offerId) {
        throw const ApiException.conflict('Esa propuesta ya no está vigente');
      }
      offer = last;
      return _accept(session, transaction, order, last.amountCents);
    });
    _announce(session, () => _notifier.counterAccepted(order, offer));
    return order;
  }

  /// El cliente acepta la propuesta [offerId] de la tienda: el envío queda
  /// aceptado, se suma al total y la tienda ya puede confirmar el pedido.
  Future<Order> accept(
    Session session,
    User customer,
    UuidValue orderId,
    UuidValue offerId,
  ) => session.db.transaction((transaction) async {
    final order = await _orders.lockOrder(session, orderId, transaction);
    final offers = await _offersOf(session, order, transaction);
    final offer = _storeOfferToAnswer(order, customer, offers, offerId);
    return _accept(session, transaction, order, offer.amountCents);
  });

  /// El cliente propone [amountCents] (menor al de la tienda) en lugar de
  /// la propuesta [offerId], con un [comment] opcional: el envío espera a la
  /// tienda. Hasta [maxCounters] veces por pedido.
  Future<Order> counter(
    Session session,
    User customer,
    UuidValue orderId,
    UuidValue offerId, {
    required int amountCents,
    String? comment,
  }) => session.db.transaction((transaction) async {
    final order = await _orders.lockOrder(session, orderId, transaction);
    final offers = await _offersOf(session, order, transaction);
    final offer = _storeOfferToAnswer(order, customer, offers, offerId);
    if (offers.where((o) => o.fromCustomer).length >= maxCounters) {
      throw const ApiException.conflict(
        'Ya usaste tus $maxCounters propuestas: acepta, cancela o recoge en '
        'tienda',
      );
    }
    if (amountCents >= offer.amountCents) {
      throw ApiException.badRequest(
        'Propón un monto menor a ${formatSoles(offer.amountCents)}',
      );
    }
    await _insertOffer(
      session,
      transaction,
      DeliveryFeeOffer(
        orderId: order.id!,
        fromCustomer: true,
        amountCents: amountCents,
        comment: comment,
        createdAt: _nextAt(offers),
      ),
    );
    return _update(
      session,
      transaction,
      order.copyWith(deliveryFeeStatus: DeliveryFeeStatus.customerCountered),
    );
  });

  /// El cliente no acepta el envío: con [RejectThen.cancel], el pedido se
  /// cancela con el motivo "No aceptaste el envío" (vuelven el stock, el vale
  /// y los usos de los códigos, y avisa como cualquier cancelación); con
  /// [RejectThen.pickup], pasa a recojo en tienda. [offerId] es la última
  /// propuesta, de la tienda o la suya (mientras espera a la tienda).
  Future<Order> reject(
    Session session,
    User customer,
    UuidValue orderId,
    UuidValue offerId, {
    required RejectThen then,
  }) async {
    final order = await session.db.transaction((transaction) async {
      final order = await _orders.lockOrder(session, orderId, transaction);
      _awaitingCustomer(order, customer);
      final last = (await _offersOf(session, order, transaction)).last;
      if (last.id != offerId) throw _stale(last);
      return switch (then) {
        RejectThen.cancel => _orders.changeStatusIn(
          session,
          transaction,
          order,
          OrderStatus.cancelled,
          by: customer,
          cancelReason: 'No aceptaste el envío',
        ),
        RejectThen.pickup => _orders.switchToPickupIn(
          session,
          transaction,
          order,
        ),
      };
    });
    if (then == RejectThen.cancel) _orders.announceStatus(session, order);
    return order;
  }

  /// Si la tienda puede proponer (o aceptar una contrapropuesta) en [order].
  void _storeMayQuote(Order order) {
    if (order.fulfillmentType != FulfillmentType.delivery ||
        order.deliveryFeeStatus == DeliveryFeeStatus.notNeeded) {
      throw const ApiException.conflict('Este pedido no lleva envío');
    }
    if (order.deliveryFeeStatus == DeliveryFeeStatus.accepted) {
      throw const ApiException.conflict('El envío ya está aceptado');
    }
    if (order.status != OrderStatus.pendingConfirmation) {
      throw const ApiException.conflict('Este pedido ya no está por confirmar');
    }
  }

  /// Si [order] es de [customer] y espera su respuesta. Ajeno, 404 (como si
  /// no existiera).
  void _awaitingCustomer(Order order, User customer) {
    if (order.customerId != customer.id) {
      throw const ApiException(404, 'Pedido no encontrado');
    }
    if (order.status != OrderStatus.pendingConfirmation) {
      throw const ApiException.conflict('El pedido ya no espera tu respuesta');
    }
    switch (order.deliveryFeeStatus) {
      case DeliveryFeeStatus.notNeeded:
        throw const ApiException.conflict('Este pedido no lleva envío');
      case DeliveryFeeStatus.accepted:
        throw const ApiException.conflict('El envío ya está aceptado');
      case DeliveryFeeStatus.toQuote:
        throw const ApiException.conflict(
          'La tienda todavía no propuso el envío',
        );
      case DeliveryFeeStatus.waitingCustomer:
      case DeliveryFeeStatus.customerCountered:
    }
  }

  /// La propuesta de la tienda que el cliente acepta o negocia: tiene que
  /// ser [offerId] y la última. Si la tienda mandó otra, o el cliente ya
  /// respondió, 409.
  DeliveryFeeOffer _storeOfferToAnswer(
    Order order,
    User customer,
    List<DeliveryFeeOffer> offers,
    UuidValue offerId,
  ) {
    _awaitingCustomer(order, customer);
    final last = offers.last;
    if (last.fromCustomer || last.id != offerId) throw _stale(last);
    return last;
  }

  /// Responder algo que ya no es lo último: o la tienda cambió el costo, o
  /// el cliente ya respondió (p. ej. desde otro teléfono).
  ApiException _stale(DeliveryFeeOffer last) => ApiException.conflict(
    last.fromCustomer
        ? 'Ya respondiste esta propuesta'
        : 'La tienda cambió el costo: revísalo',
  );

  /// El envío queda aceptado en [amountCents] y se suma al total.
  Future<Order> _accept(
    Session session,
    Transaction transaction,
    Order order,
    int amountCents,
  ) => _update(
    session,
    transaction,
    order.copyWith(
      deliveryFeeStatus: DeliveryFeeStatus.accepted,
      deliveryFeeCents: amountCents,
      totalCents: order.totalCents + amountCents,
    ),
  );

  /// Las propuestas de [order], de la primera a la última.
  Future<List<DeliveryFeeOffer>> _offersOf(
    Session session,
    Order order,
    Transaction transaction,
  ) => DeliveryFeeOffer.db.find(
    session,
    where: (offer) => offer.orderId.equals(order.id),
    orderByList: (offer) => [offer.createdAt.asc(), offer.id.asc()],
    transaction: transaction,
  );

  /// La hora de una propuesta nueva: ahora, o un milisegundo después de la
  /// última si el reloj no avanzó, así el orden por fecha es el de verdad.
  DateTime _nextAt(List<DeliveryFeeOffer> offers) {
    final now = _now().toUtc();
    final last = offers.lastOrNull?.createdAt;
    if (last == null || now.isAfter(last)) return now;
    return last.add(const Duration(milliseconds: 1));
  }

  Future<DeliveryFeeOffer> _insertOffer(
    Session session,
    Transaction transaction,
    DeliveryFeeOffer offer,
  ) => DeliveryFeeOffer.db.insertRow(session, offer, transaction: transaction);

  /// Guarda lo del envío de [order] y lo devuelve como lo leen las rutas.
  Future<Order> _update(
    Session session,
    Transaction transaction,
    Order order,
  ) async {
    await Order.db.updateRow(
      session,
      order.copyWith(updatedAt: _now().toUtc()),
      columns: (o) => [
        o.deliveryFeeStatus,
        o.deliveryFeeCents,
        o.totalCents,
        o.updatedAt,
      ],
      transaction: transaction,
    );
    return _orders.reload(session, order.id!, transaction: transaction);
  }

  /// Avisa con [notify] ya guardado el cambio; si el aviso falla, queda en
  /// el log y el cambio sigue.
  void _announce(Session session, void Function() notify) {
    try {
      notify();
    } on Object catch (error) {
      session.log(
        'No se pudo avisar del envío: $error',
        level: LogLevel.warning,
      );
    }
  }
}
