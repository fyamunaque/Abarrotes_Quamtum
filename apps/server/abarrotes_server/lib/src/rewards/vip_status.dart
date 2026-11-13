import 'package:serverpod/serverpod.dart';

/// Lo que las recompensas necesitan de los VIP: si un correo es de un VIP
/// activo (para el multiplicador y los premios solo VIP). La implementa
/// `vip` (`VipService`).
abstract interface class VipStatus {
  Future<bool> isActiveVip(Session session, String email);
}
