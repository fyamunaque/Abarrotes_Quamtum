import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Lo que las cuentas le avisan a las recompensas. La implementa `rewards`
/// (`RewardsAccountEvents`) y llega a `UsersService` por constructor, así
/// usuarios no sabe de puntos.
abstract interface class AccountEvents {
  /// Recién creada la cuenta de [user].
  Future<void> created(Session session, User user);

  /// Recién guardados los datos de [user] (el celular, el DNI).
  Future<void> profileUpdated(Session session, User user);
}

/// Sin recompensas (p. ej. en los tests de usuarios que no las usan).
class NoAccountEvents implements AccountEvents {
  const NoAccountEvents();

  @override
  Future<void> created(Session session, User user) async {}

  @override
  Future<void> profileUpdated(Session session, User user) async {}
}
