import '../../common/money.dart';
import '../../rewards/rewards.dart';

/// La configuración de las recompensas (`/rewards/settings`).
class AdminRewardSettings {
  const AdminRewardSettings({
    required this.enabled,
    required this.inactivityMonths,
    required this.vipMultiplierPercent,
    required this.pointsName,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardSettings.fromJson(Object? json) => switch (json) {
    {
          'enabled': final bool enabled,
          'vipMultiplierPercent': final int vip,
          'pointsName': final String pointsName,
        } &&
        final Map<String, Object?> map =>
      AdminRewardSettings(
        enabled: enabled,
        inactivityMonths: map['inactivityMonths'] as int?,
        vipMultiplierPercent: vip,
        pointsName: pointsName,
      ),
    _ => throw FormatException('No es la configuración de recompensas', json),
  };

  final bool enabled;

  /// Meses sin actividad para que venza el saldo; null: nunca vence.
  final int? inactivityMonths;

  /// 150 es ×1,5 para los VIP.
  final int vipMultiplierPercent;
  final String pointsName;

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'inactivityMonths': inactivityMonths,
    'vipMultiplierPercent': vipMultiplierPercent,
    'pointsName': pointsName,
  };
}

/// Qué hace que una regla dé puntos (`RewardRuleType` en apps/server).
enum RewardRuleType {
  purchase,
  productBonus,
  categoryBonus,
  campaign,
  milestone,
  referral,
}

/// Los hitos de la cuenta (`RewardMilestone` en apps/server).
enum RewardMilestone { signup, profileComplete, firstOrder }

/// Para que [AdminRewardRule.copyWith] distinga "no lo cambies" de null.
const _keep = Object();

/// Una regla de puntos del panel. Cada tipo usa sus campos (ver
/// [toBody]); las fechas son días de la tienda (`2026-12-01`) y los montos,
/// céntimos.
class AdminRewardRule {
  const AdminRewardRule({
    required this.name,
    required this.type,
    this.id,
    this.active = true,
    this.startDate,
    this.endDate,
    this.pointsPerStep,
    this.stepCents,
    this.minPurchaseCents,
    this.productId,
    this.productName,
    this.categoryId,
    this.categoryName,
    this.pointsPerUnit,
    this.multiplierPercent,
    this.milestone,
    this.points,
    this.inviterPoints,
    this.inviteePoints,
    this.used = false,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardRule.fromJson(Object? json) => switch (json) {
    {
              'id': final String id,
              'name': final String name,
              'type': final String type,
            } &&
            final Map<String, Object?> map
        when RewardRuleType.values.asNameMap()[type] != null =>
      AdminRewardRule(
        id: id,
        name: name,
        type: RewardRuleType.values.byName(type),
        active: map['active'] != false,
        startDate: map['startDate'] as String?,
        endDate: map['endDate'] as String?,
        pointsPerStep: map['pointsPerStep'] as int?,
        stepCents: switch (map['step']) {
          final String step => parseCents(step),
          _ => null,
        },
        minPurchaseCents: switch (map['minPurchase']) {
          final String amount => parseCents(amount),
          _ => null,
        },
        productId: map['productId'] as String?,
        productName: map['productName'] as String?,
        categoryId: map['categoryId'] as String?,
        categoryName: map['categoryName'] as String?,
        pointsPerUnit: map['pointsPerUnit'] as int?,
        multiplierPercent: map['multiplierPercent'] as int?,
        milestone: RewardMilestone.values.asNameMap()[map['milestone']],
        points: map['points'] as int?,
        inviterPoints: map['inviterPoints'] as int?,
        inviteePoints: map['inviteePoints'] as int?,
        used: map['used'] == true,
      ),
    _ => throw FormatException('No es una regla de puntos', json),
  };

  /// Null en una regla nueva.
  final String? id;
  final String name;
  final RewardRuleType type;
  final bool active;
  final String? startDate;
  final String? endDate;
  final int? pointsPerStep;
  final int? stepCents;
  final int? minPurchaseCents;
  final String? productId;
  final String? productName;
  final String? categoryId;
  final String? categoryName;
  final int? pointsPerUnit;
  final int? multiplierPercent;
  final RewardMilestone? milestone;
  final int? points;
  final int? inviterPoints;
  final int? inviteePoints;

  /// Ya dio puntos: no se puede borrar, se apaga.
  final bool used;

  AdminRewardRule copyWith({
    String? name,
    bool? active,
    Object? startDate = _keep,
    Object? endDate = _keep,
    Object? pointsPerStep = _keep,
    Object? stepCents = _keep,
    Object? minPurchaseCents = _keep,
    Object? productId = _keep,
    Object? categoryId = _keep,
    Object? pointsPerUnit = _keep,
    Object? multiplierPercent = _keep,
    Object? milestone = _keep,
    Object? points = _keep,
    Object? inviterPoints = _keep,
    Object? inviteePoints = _keep,
  }) {
    T? pick<T>(Object? value, T? old) =>
        identical(value, _keep) ? old : value as T?;
    return AdminRewardRule(
      id: id,
      name: name ?? this.name,
      type: type,
      active: active ?? this.active,
      startDate: pick(startDate, this.startDate),
      endDate: pick(endDate, this.endDate),
      pointsPerStep: pick(pointsPerStep, this.pointsPerStep),
      stepCents: pick(stepCents, this.stepCents),
      minPurchaseCents: pick(minPurchaseCents, this.minPurchaseCents),
      productId: pick(productId, this.productId),
      productName: productName,
      categoryId: pick(categoryId, this.categoryId),
      categoryName: categoryName,
      pointsPerUnit: pick(pointsPerUnit, this.pointsPerUnit),
      multiplierPercent: pick(multiplierPercent, this.multiplierPercent),
      milestone: pick(milestone, this.milestone),
      points: pick(points, this.points),
      inviterPoints: pick(inviterPoints, this.inviterPoints),
      inviteePoints: pick(inviteePoints, this.inviteePoints),
      used: used,
    );
  }

  /// El body de `POST` ([creating], con el tipo) o `PATCH /rewards/rules`:
  /// los campos comunes y los de su tipo, con null en los que no tiene (así
  /// un PATCH los borra). Los montos van como número.
  Map<String, Object?> toBody({required bool creating}) {
    num? amount(int? cents) => cents == null ? null : cents / 100;
    return {
      'name': name,
      if (creating) 'type': type.name,
      'active': active,
      'startDate': startDate,
      'endDate': endDate,
      ...switch (type) {
        RewardRuleType.purchase => {
          'pointsPerStep': pointsPerStep,
          'step': amount(stepCents),
          'minPurchase': amount(minPurchaseCents),
        },
        RewardRuleType.productBonus => {
          'productId': productId,
          'pointsPerUnit': pointsPerUnit,
          'pointsPerStep': pointsPerStep,
          'step': amount(stepCents),
        },
        RewardRuleType.categoryBonus => {
          'categoryId': categoryId,
          'pointsPerUnit': pointsPerUnit,
          'pointsPerStep': pointsPerStep,
          'step': amount(stepCents),
        },
        RewardRuleType.campaign => {'multiplierPercent': multiplierPercent},
        RewardRuleType.milestone => {
          'milestone': milestone?.name,
          'points': points,
        },
        RewardRuleType.referral => {
          'inviterPoints': inviterPoints,
          'inviteePoints': inviteePoints,
        },
      },
    };
  }
}

/// Un cliente en el listado de recompensas del panel.
class AdminRewardCustomer {
  const AdminRewardCustomer({
    required this.userId,
    required this.name,
    required this.email,
    required this.balance,
    this.expiresAt,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardCustomer.fromJson(Object? json) => switch (json) {
    {
          'userId': final String userId,
          'name': final String name,
          'email': final String email,
          'balance': final int balance,
        } &&
        final Map<String, Object?> map =>
      AdminRewardCustomer(
        userId: userId,
        name: name,
        email: email,
        balance: balance,
        expiresAt: switch (map['expiresAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
      ),
    _ => throw FormatException('No es un cliente', json),
  };

  final String userId;
  final String name;
  final String email;
  final int balance;
  final DateTime? expiresAt;
}

/// Un cliente en el panel: su saldo, su código, sus últimos movimientos y
/// sus últimos vales.
class AdminRewardCustomerDetail extends AdminRewardCustomer {
  const AdminRewardCustomerDetail({
    required super.userId,
    required super.name,
    required super.email,
    required super.balance,
    required this.referralCode,
    required this.entries,
    super.expiresAt,
    this.vouchers = const [],
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardCustomerDetail.fromJson(Object? json) {
    final customer = AdminRewardCustomer.fromJson(json);
    return switch (json) {
      {
        'referralCode': final String code,
        'entries': final List<Object?> entries,
      } =>
        AdminRewardCustomerDetail(
          userId: customer.userId,
          name: customer.name,
          email: customer.email,
          balance: customer.balance,
          expiresAt: customer.expiresAt,
          referralCode: code,
          entries: [for (final entry in entries) RewardEntry.fromJson(entry)],
          vouchers: switch (json['vouchers']) {
            final List<Object?> vouchers => [
              for (final voucher in vouchers)
                AdminRewardVoucher.fromJson(voucher),
            ],
            _ => const [],
          },
        ),
      _ => throw FormatException('No es un cliente con su historial', json),
    };
  }

  final String referralCode;
  final List<RewardEntry> entries;
  final List<AdminRewardVoucher> vouchers;
}

/// Lo del mes de la tienda (dado, canjeado, vencido, el neto de los ajustes
/// y lo devuelto), los vales disponibles hoy y los premios más canjeados.
typedef AdminRewardSummary = ({
  int earned,
  int redeemed,
  int expired,
  int adjusted,
  int refunded,
  int availableVouchers,
  List<AdminTopItem> topItems,
});

/// Un premio del catálogo, como lo lee y lo manda el panel
/// (`/rewards/items`). Cada tipo usa sus campos (ver [toBody]); las fechas
/// son días de la tienda (`2026-12-01`) y los montos, céntimos.
class AdminRewardItem {
  const AdminRewardItem({
    required this.name,
    required this.type,
    required this.pointsCost,
    required this.voucherValidityDays,
    this.id,
    this.description,
    this.imageUrl,
    this.active = true,
    this.startDate,
    this.endDate,
    this.amountCents,
    this.percent,
    this.maxDiscountCents,
    this.minPurchaseCents,
    this.productId,
    this.productName,
    this.quantity,
    this.stock,
    this.perCustomerLimit,
    this.vipOnly = false,
    this.redeemed = 0,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardItem.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'name': final String name,
          'pointsCost': final int pointsCost,
          'voucherValidityDays': final int days,
        } &&
        final Map<String, Object?> map =>
      AdminRewardItem(
        id: id,
        name: name,
        type: RewardItemType.fromName(map['type']),
        pointsCost: pointsCost,
        voucherValidityDays: days,
        description: map['description'] as String?,
        imageUrl: map['imageUrl'] as String?,
        active: map['active'] != false,
        startDate: map['startDate'] as String?,
        endDate: map['endDate'] as String?,
        amountCents: _cents(map['amount']),
        percent: map['percent'] as int?,
        maxDiscountCents: _cents(map['maxDiscount']),
        minPurchaseCents: _cents(map['minPurchase']),
        productId: map['productId'] as String?,
        productName: map['productName'] as String?,
        quantity: map['quantity'] as int?,
        stock: map['stock'] as int?,
        perCustomerLimit: map['perCustomerLimit'] as int?,
        vipOnly: map['vipOnly'] == true,
        redeemed: map['redeemed'] as int? ?? 0,
      ),
    _ => throw FormatException('No es un premio', json),
  };

  final String? id;
  final String name;
  final RewardItemType type;
  final int pointsCost;
  final int voucherValidityDays;
  final String? description;

  /// Una URL externa o la ruta de la foto subida (`/images/rewards/…`).
  final String? imageUrl;
  final bool active;
  final String? startDate;
  final String? endDate;
  final int? amountCents;
  final int? percent;
  final int? maxDiscountCents;
  final int? minPurchaseCents;
  final String? productId;
  final String? productName;
  final int? quantity;
  final int? stock;
  final int? perCustomerLimit;
  final bool vipOnly;

  /// Cuántos vales se dieron (sin los anulados).
  final int redeemed;

  /// El body de `POST` (con [creating], también `type`) y `PATCH`: los
  /// campos comunes y los de su tipo, los montos en soles. En un PATCH, un
  /// campo opcional en null se borra.
  Map<String, Object?> toBody({required bool creating}) {
    num? amount(int? cents) => cents == null ? null : cents / 100;
    return {
      'name': name,
      if (creating) 'type': type.name,
      'description': description,
      'imageUrl': imageUrl,
      'pointsCost': pointsCost,
      'active': active,
      'startDate': startDate,
      'endDate': endDate,
      'stock': stock,
      'perCustomerLimit': perCustomerLimit,
      'vipOnly': vipOnly,
      'voucherValidityDays': voucherValidityDays,
      ...switch (type) {
        RewardItemType.discountFixed => {
          'amount': amount(amountCents),
          'minPurchase': amount(minPurchaseCents),
        },
        RewardItemType.discountPercent => {
          'percent': percent,
          'maxDiscount': amount(maxDiscountCents),
          'minPurchase': amount(minPurchaseCents),
        },
        RewardItemType.freeProduct => {
          'productId': productId,
          'quantity': quantity,
        },
        RewardItemType.inStorePrize => const <String, Object?>{},
      },
    };
  }
}

/// Un vale, para el panel: el premio, su estado y, si se cargó, el
/// cliente; con quién lo entregó o por qué se anuló.
class AdminRewardVoucher {
  const AdminRewardVoucher({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.status,
    required this.pointsSpent,
    required this.expiresAt,
    this.usedAt,
    this.orderId,
    this.deliveredByEmail,
    this.cancelReason,
    this.customerName,
    this.customerEmail,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory AdminRewardVoucher.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'code': final String code,
          'name': final String name,
          'pointsSpent': final int pointsSpent,
          'expiresAt': final String expiresAt,
        } &&
        final Map<String, Object?> map =>
      AdminRewardVoucher(
        id: id,
        code: code,
        name: name,
        type: RewardItemType.fromName(map['type']),
        status: RewardVoucherStatus.fromName(map['status']),
        pointsSpent: pointsSpent,
        expiresAt: DateTime.parse(expiresAt),
        usedAt: switch (map['usedAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
        orderId: map['orderId'] as String?,
        deliveredByEmail: map['deliveredByEmail'] as String?,
        cancelReason: map['cancelReason'] as String?,
        customerName: switch (map['customer']) {
          {'name': final String name} => name,
          _ => null,
        },
        customerEmail: switch (map['customer']) {
          {'email': final String email} => email,
          _ => null,
        },
      ),
    _ => throw FormatException('No es un vale', json),
  };

  final String id;
  final String code;
  final String name;
  final RewardItemType type;
  final RewardVoucherStatus status;
  final int pointsSpent;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final String? orderId;
  final String? deliveredByEmail;
  final String? cancelReason;
  final String? customerName;
  final String? customerEmail;

  /// Si se puede entregar en la tienda: un premio en tienda disponible.
  bool get deliverable =>
      type == RewardItemType.inStorePrize &&
      status == RewardVoucherStatus.available;

  /// El mismo vale con otro estado (al entregarlo o anularlo).
  AdminRewardVoucher withStatus(RewardVoucherStatus status) =>
      AdminRewardVoucher(
        id: id,
        code: code,
        name: name,
        type: type,
        status: status,
        pointsSpent: pointsSpent,
        expiresAt: expiresAt,
        usedAt: usedAt,
        orderId: orderId,
        deliveredByEmail: deliveredByEmail,
        cancelReason: cancelReason,
        customerName: customerName,
        customerEmail: customerEmail,
      );
}

/// Un premio entre los más canjeados.
typedef AdminTopItem = ({String id, String name, int redeemed});

int? _cents(Object? amount) => amount is String ? parseCents(amount) : null;
