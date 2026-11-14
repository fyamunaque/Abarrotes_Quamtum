import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/rewards/reward_ledger.dart';
import 'package:serverpod/serverpod.dart';

/// Enciende las recompensas, con vencimiento a los [inactivityMonths] meses.
Future<RewardSettings> enableRewards(
  Session session, {
  int? inactivityMonths = 12,
  int vipMultiplierPercent = 100,
}) => RewardSettings.db.insertRow(
  session,
  RewardSettings(
    enabled: true,
    inactivityMonths: inactivityMonths,
    vipMultiplierPercent: vipMultiplierPercent,
  ),
);

/// Un premio del catálogo: por defecto, "S/ 10 menos" por 100 puntos, sin
/// límite de stock ni por cliente y con vales de 30 días.
Future<RewardItem> insertRewardItem(
  Session session, {
  String name = 'S/ 10 menos',
  RewardItemType type = RewardItemType.discountFixed,
  int pointsCost = 100,
  int? amountCents = 1000,
  int? percent,
  int? maxDiscountCents,
  int? minPurchaseCents,
  UuidValue? productId,
  int? quantity,
  int? stock,
  int? perCustomerLimit,
  bool vipOnly = false,
  bool active = true,
  DateTime? startDate,
  DateTime? endDate,
  int voucherValidityDays = 30,
}) => RewardItem.db.insertRow(
  session,
  RewardItem(
    name: name,
    type: type,
    pointsCost: pointsCost,
    amountCents: amountCents,
    percent: percent,
    maxDiscountCents: maxDiscountCents,
    minPurchaseCents: minPurchaseCents,
    productId: productId,
    quantity: quantity,
    stock: stock,
    perCustomerLimit: perCustomerLimit,
    vipOnly: vipOnly,
    active: active,
    startDate: startDate,
    endDate: endDate,
    voucherValidityDays: voucherValidityDays,
  ),
);

/// Un vale de [item] para [user], escrito directo (sin canjear).
Future<RewardVoucher> insertVoucher(
  Session session,
  User user,
  RewardItem item, {
  required String code,
  required DateTime expiresAt,
  RewardVoucherStatus status = RewardVoucherStatus.available,
}) => RewardVoucher.db.insertRow(
  session,
  RewardVoucher(
    code: code,
    userId: user.id!,
    itemId: item.id!,
    name: item.name,
    type: item.type,
    amountCents: item.amountCents,
    percent: item.percent,
    maxDiscountCents: item.maxDiscountCents,
    minPurchaseCents: item.minPurchaseCents,
    productId: item.productId,
    quantity: item.quantity,
    pointsSpent: item.pointsCost,
    status: status,
    expiresAt: expiresAt,
  ),
);

/// Da [points] a [user] (un movimiento `earned`).
Future<void> givePoints(
  Session session,
  RewardLedger ledger,
  User user,
  int points,
) => session.db.transaction(
  (transaction) => ledger.credit(
    session,
    userId: user.id!,
    points: points,
    kind: RewardEntryKind.earned,
    transaction: transaction,
  ),
);
