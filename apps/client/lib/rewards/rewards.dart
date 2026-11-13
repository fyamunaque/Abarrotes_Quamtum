/// Qué fue un movimiento de puntos (`RewardEntryKind` en apps/server).
enum RewardEntryKind {
  earned,
  redeemed,
  expired,
  adjusted,
  refunded;

  /// El de [name]; uno que esta versión de la app no conoce cuenta como
  /// ajuste (se muestra con su signo y su motivo, si tiene).
  static RewardEntryKind fromName(Object? name) =>
      values.asNameMap()[name] ?? adjusted;
}

/// Las recompensas de la cuenta (`GET /rewards/me`): si están encendidas,
/// cómo se llaman los puntos, el saldo, cuándo vence si no hay actividad,
/// el código para invitar, si todavía puede escribir el de quien lo invitó y
/// el multiplicador VIP (solo si es VIP).
class RewardsMe {
  const RewardsMe({
    required this.enabled,
    required this.pointsName,
    required this.balance,
    required this.referralCode,
    this.expiresAt,
    this.canSetReferrer = false,
    this.vipMultiplier,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory RewardsMe.fromJson(Object? json) => switch (json) {
    {
          'enabled': final bool enabled,
          'pointsName': final String pointsName,
          'balance': final int balance,
          'referralCode': final String referralCode,
        } &&
        final Map<String, Object?> map =>
      RewardsMe(
        enabled: enabled,
        pointsName: pointsName,
        balance: balance,
        referralCode: referralCode,
        expiresAt: switch (map['expiresAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
        canSetReferrer: map['canSetReferrer'] == true,
        vipMultiplier: (map['vipMultiplier'] as num?)?.toDouble(),
      ),
    _ => throw FormatException('No son las recompensas', json),
  };

  final bool enabled;
  final String pointsName;
  final int balance;
  final String referralCode;
  final DateTime? expiresAt;
  final bool canSetReferrer;
  final double? vipMultiplier;
}

/// Un movimiento del historial de puntos: positivo al ganar o devolver,
/// negativo al canjear, vencer o quitar.
class RewardEntry {
  const RewardEntry({
    required this.id,
    required this.points,
    required this.kind,
    required this.createdAt,
    this.reason,
    this.orderNumber,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory RewardEntry.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'points': final int points,
          'createdAt': final String createdAt,
        } &&
        final Map<String, Object?> map =>
      RewardEntry(
        id: id,
        points: points,
        kind: RewardEntryKind.fromName(map['kind']),
        createdAt: DateTime.parse(createdAt),
        reason: map['reason'] as String?,
        orderNumber: map['orderNumber'] as int?,
      ),
    _ => throw FormatException('No es un movimiento de puntos', json),
  };

  final String id;
  final int points;
  final RewardEntryKind kind;
  final DateTime createdAt;

  /// El motivo de un ajuste del personal.
  final String? reason;

  /// El pedido que dio los puntos, si vino de uno.
  final int? orderNumber;
}
