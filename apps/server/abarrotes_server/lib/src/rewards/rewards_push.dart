import 'dart:async';

// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../generated/protocol.dart';
import '../push/device_push.dart';
import '../push/push_sender.dart';

/// Avisa por push al cliente cuántos puntos le dio un pedido entregado:
/// "Ganaste 20 puntos con tu pedido N.º 1024.", con el nombre de los puntos
/// de la configuración.
class RewardsPush {
  RewardsPush({required this._sender, required this._run});

  final PushSender _sender;
  final SessionRunner _run;

  /// En segundo plano, con su propia sesión: el pedido ya se guardó y la
  /// respuesta no espera. Si algo falla, queda en el log de esa sesión.
  void announce(Order order) {
    if ((order.pointsEarned ?? 0) <= 0) return;
    unawaited(
      _run((session) => notifyNow(session, order)).catchError((Object _) {
        // withSession ya lo dejó en el log.
      }),
    );
  }

  /// Manda el aviso de [order] y deja el resumen en el log.
  Future<PushSummary> notifyNow(Session session, Order order) async {
    final points = order.pointsEarned ?? 0;
    if (points <= 0) return (sent: 0, invalid: 0, failed: 0);
    if (!_sender.enabled) {
      session.log(
        'Aviso push de los puntos del pedido ${order.id}: el envío push no '
        'está configurado (fcmServiceAccountFile)',
      );
      return (sent: 0, invalid: 0, failed: 0);
    }
    final settings = await RewardSettings.db.findFirstRow(session);
    final name = settings?.pointsName ?? 'puntos';
    final devices = await DeviceToken.db.find(
      session,
      where: (device) => device.userId.equals(order.customerId),
    );
    final summary = await pushToDevices(
      session,
      _sender,
      devices,
      PushMessage(
        title: 'Ganaste $name',
        body: 'Ganaste $points $name con tu pedido N.º ${order.number}.',
        data: {'type': 'reward_points', 'orderId': order.id.toString()},
      ),
    );
    session.log(
      'Aviso push de los puntos del pedido ${order.id}: ${summary.sent} '
      'enviados, ${summary.invalid} tokens inválidos borrados, '
      '${summary.failed} fallidos',
      level: summary.failed > 0 ? LogLevel.warning : LogLevel.info,
    );
    return summary;
  }
}
