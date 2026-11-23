// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../generated/protocol.dart';
import 'delivery_fee_service.dart';
import 'orders_routes.dart';

/// El envío acordado de un pedido a domicilio. La tienda
/// (`orders.updateStatus`) propone el costo y acepta una contrapropuesta;
/// el dueño del pedido (con cuenta) acepta, negocia o rechaza (cancelar o
/// pasar a recojo). Cada una responde el pedido como lo lee quien llama.
List<RouteEntry> deliveryFeeRoutes(DeliveryFeeService fees, Guards guards) {
  Route staff(ApiHandler handler) => guards.require(
    Permission.ordersUpdateStatus,
    ApiRoute(Method.post, handler),
  );
  Route customer(ApiHandler handler) =>
      guards.signedIn(ApiRoute(Method.post, handler));
  Response asCustomer(Order order) =>
      jsonResponse(200, orderJson(order, withCodes: true));

  return [
    (
      '/orders/:id/delivery-fee',
      // {amount}, de S/ 0 a S/ 200: reemplaza a la propuesta anterior.
      staff((session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'amount'},
        );
        final amount = body.cents('amount', minCents: 0, maxCents: 20000);
        body.check();
        final order = await fees.propose(
          session,
          request.currentUser,
          id,
          amount!,
        );
        return jsonResponse(200, panelOrderJson(request, order));
      }),
    ),
    (
      '/orders/:id/delivery-fee/accept-counter',
      // {offerId}: la contrapropuesta del cliente.
      staff((session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'offerId'},
        );
        final offerId = body.uuid('offerId');
        body.check();
        final order = await fees.acceptCounter(
          session,
          request.currentUser,
          id,
          offerId!,
        );
        return jsonResponse(200, panelOrderJson(request, order));
      }),
    ),
    (
      '/orders/:id/delivery-fee/accept',
      // {offerId}: la última propuesta de la tienda.
      customer((session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'offerId'},
        );
        final offerId = body.uuid('offerId');
        body.check();
        return asCustomer(
          await fees.accept(session, request.currentUser, id, offerId!),
        );
      }),
    ),
    (
      '/orders/:id/delivery-fee/counter',
      // {offerId, amount, comment?}: un monto menor al de la tienda, con un
      // comentario de hasta 140 caracteres.
      customer((session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'offerId', 'amount', 'comment'},
        );
        final offerId = body.uuid('offerId');
        final amount = body.cents('amount', minCents: 0, maxCents: 20000);
        final comment = body.text(
          'comment',
          maxLength: 140,
          required: false,
          nullable: true,
        );
        body.check();
        return asCustomer(
          await fees.counter(
            session,
            request.currentUser,
            id,
            offerId!,
            amountCents: amount!,
            comment: comment,
          ),
        );
      }),
    ),
    (
      '/orders/:id/delivery-fee/reject',
      // {offerId, then: cancel | pickup}: la última propuesta (de la tienda
      // o la suya).
      customer((session, request) async {
        final id = idParam(request);
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'offerId', 'then'},
        );
        final offerId = body.uuid('offerId');
        final then = body.oneOf('then', RejectThen.values);
        body.check();
        return asCustomer(
          await fees.reject(
            session,
            request.currentUser,
            id,
            offerId!,
            then: then!,
          ),
        );
      }),
    ),
  ];
}
