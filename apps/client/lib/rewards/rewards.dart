import '../common/money.dart';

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

/// Qué da un premio (`RewardItemType` en apps/server).
enum RewardItemType {
  /// Un descuento fijo en un pedido.
  discountFixed,

  /// Un porcentaje de un pedido, con tope.
  discountPercent,

  /// Un producto gratis en un pedido.
  freeProduct,

  /// Un premio que se entrega en la tienda.
  inStorePrize;

  /// El de [name]; uno que esta versión de la app no conoce cuenta como
  /// premio en tienda (se canjea y se muestra el código).
  static RewardItemType fromName(Object? name) =>
      values.asNameMap()[name] ?? inStorePrize;
}

/// En qué está un vale (`RewardVoucherStatus` en apps/server).
enum RewardVoucherStatus {
  available,
  used,
  expired,
  cancelled;

  /// El de [name]; uno desconocido cuenta como anulado (ya no se usa).
  static RewardVoucherStatus fromName(Object? name) =>
      values.asNameMap()[name] ?? cancelled;
}

/// Un premio del catálogo como lo ve el cliente (`GET /rewards/catalog`):
/// cuánto cuesta, cuántos puntos le faltan y si lo puede canjear ahora.
class RewardCatalogItem {
  const RewardCatalogItem({
    required this.id,
    required this.name,
    required this.type,
    required this.pointsCost,
    this.description,
    this.imageUrl,
    this.missingPoints = 0,
    this.soldOut = false,
    this.vipOnly = false,
    this.available = false,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory RewardCatalogItem.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'name': final String name,
          'pointsCost': final int pointsCost,
        } &&
        final Map<String, Object?> map =>
      RewardCatalogItem(
        id: id,
        name: name,
        type: RewardItemType.fromName(map['type']),
        pointsCost: pointsCost,
        description: map['description'] as String?,
        imageUrl: map['imageUrl'] as String?,
        missingPoints: map['missingPoints'] as int? ?? 0,
        soldOut: map['soldOut'] == true,
        vipOnly: map['vipOnly'] == true,
        available: map['available'] == true,
      ),
    _ => throw FormatException('No es un premio', json),
  };

  final String id;
  final String name;
  final RewardItemType type;
  final int pointsCost;
  final String? description;

  /// Una URL externa o la ruta de la foto subida (`/images/rewards/…`).
  final String? imageUrl;

  /// Cuántos puntos le faltan (0 si le alcanza).
  final int missingPoints;
  final bool soldOut;
  final bool vipOnly;

  /// Si lo puede canjear ahora: le alcanza, quedan, no llegó a su límite y,
  /// si es solo VIP, lo es.
  final bool available;
}

/// Un vale de la cuenta (`GET /rewards/me/vouchers`): lo que dejó un canje,
/// con su código y su vencimiento.
class RewardVoucher {
  const RewardVoucher({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.pointsSpent,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.amountCents,
    this.percent,
    this.minPurchaseCents,
    this.usedAt,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory RewardVoucher.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'code': final String code,
          'name': final String name,
          'pointsSpent': final int pointsSpent,
          'createdAt': final String createdAt,
          'expiresAt': final String expiresAt,
        } &&
        final Map<String, Object?> map =>
      RewardVoucher(
        id: id,
        code: code,
        name: name,
        type: RewardItemType.fromName(map['type']),
        pointsSpent: pointsSpent,
        status: RewardVoucherStatus.fromName(map['status']),
        createdAt: DateTime.parse(createdAt),
        expiresAt: DateTime.parse(expiresAt),
        amountCents: _cents(map['amount']),
        percent: map['percent'] as int?,
        minPurchaseCents: _cents(map['minPurchase']),
        usedAt: switch (map['usedAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
      ),
    _ => throw FormatException('No es un vale', json),
  };

  final String id;
  final String code;
  final String name;
  final RewardItemType type;
  final int pointsSpent;
  final RewardVoucherStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int? amountCents;
  final int? percent;
  final int? minPurchaseCents;
  final DateTime? usedAt;
}

int? _cents(Object? amount) => amount is String ? parseCents(amount) : null;
