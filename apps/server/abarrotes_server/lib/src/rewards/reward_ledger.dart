// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/pagination.dart';
import '../generated/protocol.dart';
import 'points_calculator.dart';
import 'referral_code.dart';

/// Un movimiento del historial, con el número del pedido si vino de uno.
typedef RewardEntryRow = ({RewardPointEntry entry, int? orderNumber});

/// Los puntos de cada cliente: su cuenta (creada la primera vez que hace
/// falta), el libro de movimientos y el vencimiento por inactividad.
///
/// Todo lo que mueve el saldo bloquea la fila de la cuenta: dos movimientos
/// del mismo cliente van de a uno. Por eso un movimiento con
/// `idempotencyKey` (un pedido, un hito, un referido) se busca antes de
/// escribirlo; el índice único es el respaldo.
class RewardLedger {
  RewardLedger({DateTime Function()? now, String Function()? newCode})
    : _now = now ?? DateTime.now,
      _newCode = newCode ?? randomRewardCode;

  final DateTime Function() _now;
  final String Function() _newCode;

  /// Cuántas veces se prueba otro código si el elegido ya existe.
  static const _codeAttempts = 10;

  /// La hora del libro, en UTC: la misma para los canjes y los vales.
  DateTime now() => _now().toUtc();

  /// La configuración. Si todavía no se guardó ninguna, la de por defecto
  /// ([defaultRewardSettings]), sin escribirla.
  Future<RewardSettings> settings(
    Session session, {
    Transaction? transaction,
  }) async =>
      await RewardSettings.db.findFirstRow(
        session,
        transaction: transaction,
      ) ??
      defaultRewardSettings();

  /// La cuenta de [userId], creada si no existe, con el vencimiento ya
  /// aplicado. Con [lock], queda bloqueada hasta el fin de [transaction].
  Future<RewardAccount> account(
    Session session,
    UuidValue userId, {
    required Transaction transaction,
    bool lock = false,
  }) async {
    var account =
        await _find(session, userId, transaction, lock: lock) ??
        await _create(session, userId, transaction);
    final settings = await this.settings(session, transaction: transaction);
    if (!_expired(account, settings)) return account;
    // Para vencer hay que tenerla bloqueada: si no, dos lecturas a la vez
    // vencerían el mismo saldo dos veces.
    if (!lock) {
      account = (await _find(session, userId, transaction, lock: true))!;
      if (!_expired(account, settings)) return account;
    }
    await RewardPointEntry.db.insertRow(
      session,
      RewardPointEntry(
        userId: userId,
        points: -account.balance,
        kind: RewardEntryKind.expired,
        createdAt: _now().toUtc(),
      ),
      transaction: transaction,
    );
    // El vencimiento no cuenta como actividad.
    return RewardAccount.db.updateRow(
      session,
      account.copyWith(balance: 0),
      transaction: transaction,
    );
  }

  /// Escribe un movimiento de [points] (positivos o negativos) y mueve el
  /// saldo y la última actividad. Devuelve los puntos escritos: 0 si ya
  /// había un movimiento con [idempotencyKey], sin tocar nada.
  Future<int> credit(
    Session session, {
    required UuidValue userId,
    required int points,
    required RewardEntryKind kind,
    required Transaction transaction,
    String? idempotencyKey,
    UuidValue? ruleId,
    UuidValue? orderId,
    UuidValue? voucherId,
    String? staffEmail,
    String? reason,
  }) async {
    final account = await this.account(
      session,
      userId,
      transaction: transaction,
      lock: true,
    );
    if (idempotencyKey != null &&
        await RewardPointEntry.db.findFirstRow(
              session,
              where: (entry) => entry.idempotencyKey.equals(idempotencyKey),
              transaction: transaction,
            ) !=
            null) {
      return 0;
    }
    if (points == 0) return 0;
    final now = _now().toUtc();
    await RewardPointEntry.db.insertRow(
      session,
      RewardPointEntry(
        userId: userId,
        points: points,
        kind: kind,
        ruleId: ruleId,
        orderId: orderId,
        voucherId: voucherId,
        staffEmail: staffEmail,
        reason: reason,
        idempotencyKey: idempotencyKey,
        createdAt: now,
      ),
      transaction: transaction,
    );
    await RewardAccount.db.updateRow(
      session,
      account.copyWith(balance: account.balance + points, lastActivityAt: now),
      transaction: transaction,
    );
    return points;
  }

  /// Los puntos del hito [milestone] para [userId], una sola vez por
  /// cliente: con las recompensas encendidas y una regla de ese hito
  /// vigente. Devuelve los puntos dados (0 si no había regla o ya lo tenía).
  Future<int> grantMilestone(
    Session session,
    UuidValue userId,
    RewardMilestone milestone,
    Transaction transaction,
  ) async {
    final rule = await _currentRule(
      session,
      transaction,
      (rule) =>
          rule.type.equals(RewardRuleType.milestone) &
          rule.milestone.equals(milestone),
    );
    final points = rule?.points ?? 0;
    if (rule == null || points <= 0) return 0;
    return credit(
      session,
      userId: userId,
      points: points,
      kind: RewardEntryKind.earned,
      idempotencyKey: 'milestone:${milestone.name}:$userId',
      ruleId: rule.id,
      // Lo que ve el cliente en su historial.
      reason: switch (milestone) {
        RewardMilestone.signup => 'Por crear tu cuenta',
        RewardMilestone.profileComplete => 'Por completar tu cuenta',
        RewardMilestone.firstOrder => 'Por tu primer pedido',
      },
      transaction: transaction,
    );
  }

  /// Los puntos del referido de [inviteeId], que acaba de recibir su primer
  /// pedido: si alguien lo invitó y hay una regla de referidos vigente, a
  /// quien invitó y al invitado, una sola vez.
  Future<void> grantReferral(
    Session session,
    UuidValue inviteeId,
    Transaction transaction,
  ) async {
    final rule = await _currentRule(
      session,
      transaction,
      (rule) => rule.type.equals(RewardRuleType.referral),
    );
    if (rule == null) return;
    final invitee = await account(session, inviteeId, transaction: transaction);
    final inviterId = invitee.referredByUserId;
    if (inviterId == null) return;
    for (final (userId, points, role, reason) in [
      (inviterId, rule.inviterPoints ?? 0, 'inviter', 'Por invitar a un amigo'),
      (
        inviteeId,
        rule.inviteePoints ?? 0,
        'invitee',
        'Por aceptar una invitación',
      ),
    ]) {
      if (points <= 0) continue;
      await credit(
        session,
        userId: userId,
        points: points,
        kind: RewardEntryKind.earned,
        idempotencyKey: 'referral:$inviteeId:$role',
        ruleId: rule.id,
        reason: reason,
        transaction: transaction,
      );
    }
  }

  /// La primera regla encendida que cumple [where] y rige ahora, con las
  /// recompensas encendidas; null si no hay.
  Future<RewardRule?> _currentRule(
    Session session,
    Transaction transaction,
    Expression Function(RewardRuleTable rule) where,
  ) async {
    final settings = await this.settings(session, transaction: transaction);
    if (!settings.enabled) return null;
    final now = _now().toUtc();
    final rules = await RewardRule.db.find(
      session,
      where: (rule) => rule.active.equals(true) & where(rule),
      orderBy: (rule) => rule.createdAt,
      transaction: transaction,
    );
    for (final rule in rules) {
      if (ruleAppliesOn(rule, now)) return rule;
    }
    return null;
  }

  /// Los movimientos de [userId], el más nuevo primero, de a [page], con el
  /// número del pedido de los que vinieron de uno.
  Future<(List<RewardEntryRow>, int)> entries(
    Session session,
    UuidValue userId,
    PageQuery page,
  ) async {
    Expression where(RewardPointEntryTable entry) =>
        entry.userId.equals(userId);
    final rows = await RewardPointEntry.db.find(
      session,
      where: where,
      orderByList: (entry) => [entry.createdAt.desc(), entry.id.desc()],
      limit: page.limit,
      offset: page.offset,
    );
    final total = await RewardPointEntry.db.count(session, where: where);
    final orderIds = {for (final row in rows) ?row.orderId};
    final numbers = {
      if (orderIds.isNotEmpty)
        for (final order in await Order.db.find(
          session,
          where: (order) => order.id.inSet(orderIds),
        ))
          order.id!: order.number,
    };
    return (
      [for (final row in rows) (entry: row, orderNumber: numbers[row.orderId])],
      total,
    );
  }

  /// Cuándo vence el saldo de [account] si no tiene actividad: null si no
  /// vence (sin saldo, sin [RewardSettings.inactivityMonths] o con el
  /// módulo apagado, cuando no hay cómo tener actividad).
  DateTime? expiresAt(RewardAccount account, RewardSettings settings) {
    final months = settings.inactivityMonths;
    if (months == null || !settings.enabled || account.balance <= 0) {
      return null;
    }
    return _addMonths(account.lastActivityAt.toUtc(), months);
  }

  bool _expired(RewardAccount account, RewardSettings settings) {
    final at = expiresAt(account, settings);
    return at != null && !_now().toUtc().isBefore(at);
  }

  Future<RewardAccount?> _find(
    Session session,
    UuidValue userId,
    Transaction transaction, {
    required bool lock,
  }) => RewardAccount.db.findFirstRow(
    session,
    where: (account) => account.userId.equals(userId),
    lockMode: lock ? LockMode.forUpdate : null,
    transaction: transaction,
  );

  /// La crea dentro de un savepoint: si otra petición la creó a la vez (o
  /// el código salió repetido), se deshace solo ese intento y se lee la que
  /// quedó.
  Future<RewardAccount> _create(
    Session session,
    UuidValue userId,
    Transaction transaction,
  ) async {
    for (var attempt = 0; attempt < _codeAttempts; attempt++) {
      final savepoint = await transaction.createSavepoint();
      try {
        final created = await RewardAccount.db.insertRow(
          session,
          RewardAccount(
            userId: userId,
            lastActivityAt: _now().toUtc(),
            referralCode: _newCode(),
          ),
          transaction: transaction,
        );
        await savepoint.release();
        return created;
      } on DatabaseUniqueViolationException {
        await savepoint.rollback();
        final existing = await _find(session, userId, transaction, lock: false);
        if (existing != null) return existing;
        // Si no, el que chocó fue el código: se prueba con otro.
      }
    }
    throw StateError('No se pudo crear la cuenta de puntos de $userId');
  }
}

/// La configuración antes de guardar ninguna: apagada, con vencimiento a los
/// 12 meses sin actividad y sin multiplicador VIP.
RewardSettings defaultRewardSettings() => RewardSettings(inactivityMonths: 12);

/// [from] más [months] meses, con el día ajustado al último del mes si no
/// existe (31 de enero + 1 mes = 28 de febrero).
DateTime _addMonths(DateTime from, int months) {
  final total = from.year * 12 + (from.month - 1) + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(
    year,
    month,
    from.day > lastDay ? lastDay : from.day,
    from.hour,
    from.minute,
    from.second,
    from.millisecond,
    from.microsecond,
  );
}
