import 'dart:async';

// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/money.dart';
import '../generated/protocol.dart';
import '../push/device_push.dart';
import '../push/push_sender.dart';
import 'delivery_fee_notifier.dart';

/// Avisa por push al dueño del pedido lo del envío, en cada uno de sus
/// dispositivos, con el mismo envío push que los cambios de estado.
class PushDeliveryFeeNotifier implements DeliveryFeeNotifier {
  PushDeliveryFeeNotifier({required this._sender, required this._run});

  final PushSender _sender;
  final SessionRunner _run;

  @override
  void proposed(Order order, DeliveryFeeOffer offer) =>
      _send(order, deliveryFeeProposedMessage(order, offer));

  @override
  void counterAccepted(Order order, DeliveryFeeOffer offer) =>
      _send(order, deliveryFeeCounterAcceptedMessage(order, offer));

  /// En segundo plano, con su propia sesión: lo del envío ya se guardó. Si
  /// falla, queda en el log de esa sesión.
  void _send(Order order, PushMessage message) {
    unawaited(
      _run((session) async {
        if (!_sender.enabled) {
          session.log(
            'Aviso push del envío del pedido ${order.id}: el envío push no '
            'está configurado (fcmServiceAccountFile)',
          );
          return;
        }
        final devices = await DeviceToken.db.find(
          session,
          where: (device) => device.userId.equals(order.customerId),
        );
        final summary = await pushToDevices(session, _sender, devices, message);
        session.log(
          'Aviso push del envío del pedido ${order.id}: ${summary.sent} '
          'enviados, ${summary.invalid} tokens inválidos borrados, '
          '${summary.failed} fallidos',
          level: summary.failed > 0 ? LogLevel.warning : LogLevel.info,
        );
      }).catchError((Object _) {
        // withSession ya lo dejó en el log.
      }),
    );
  }
}

/// "El envío de tu pedido N.º 1024 cuesta S/ 6.20: ábrelo para responder".
/// Los datos dicen a la app qué pedido abrir; la dirección no va (se ve en
/// la pantalla bloqueada).
PushMessage deliveryFeeProposedMessage(Order order, DeliveryFeeOffer offer) =>
    PushMessage(
      title: 'El costo de tu envío',
      body:
          'El envío de ${_yourOrder(order)} cuesta '
          '${formatSoles(offer.amountCents)}: ábrelo para responder',
      data: _data(order),
    );

/// "La tienda aceptó tu propuesta: el envío queda en S/ 5.00".
PushMessage deliveryFeeCounterAcceptedMessage(
  Order order,
  DeliveryFeeOffer offer,
) => PushMessage(
  title: 'Tu envío quedó acordado',
  body:
      'La tienda aceptó tu propuesta: el envío queda en '
      '${formatSoles(offer.amountCents)}',
  data: _data(order),
);

String _yourOrder(Order order) => switch (order.number) {
  final number? => 'tu pedido N.º $number',
  null => 'tu pedido',
};

Map<String, String> _data(Order order) => {
  'type': 'delivery_fee',
  'orderId': order.id.toString(),
  'deliveryFeeStatus': order.deliveryFeeStatus.name,
};
