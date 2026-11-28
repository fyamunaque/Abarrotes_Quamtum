import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../users/account_events.dart';
import 'reward_ledger.dart';

/// Los hitos de la cuenta (ver [AccountEvents]): crearla da `signup` y
/// tener celular y DNI, `profileComplete`. Una sola vez por cliente.
class RewardsAccountEvents implements AccountEvents {
  RewardsAccountEvents({required this._ledger});

  final RewardLedger _ledger;

  @override
  Future<void> created(Session session, User user) => session.db.transaction(
    (transaction) => _ledger.grantMilestone(
      session,
      user.id!,
      RewardMilestone.signup,
      transaction,
    ),
  );

  @override
  Future<void> profileUpdated(Session session, User user) async {
    if (!isProfileComplete(user)) return;
    await session.db.transaction(
      (transaction) => _ledger.grantMilestone(
        session,
        user.id!,
        RewardMilestone.profileComplete,
        transaction,
      ),
    );
  }
}

/// Si [user] tiene lo que pide el hito `profileComplete`: celular y DNI. La
/// dirección no cuenta: no se guarda en la cuenta sino en cada pedido.
bool isProfileComplete(User user) =>
    (user.phone?.isNotEmpty ?? false) && (user.dni?.isNotEmpty ?? false);
