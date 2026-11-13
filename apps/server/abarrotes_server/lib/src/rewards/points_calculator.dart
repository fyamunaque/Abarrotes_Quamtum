import '../generated/protocol.dart';
import '../orders/order_events.dart';

/// Si [rule] vale en [at]: encendida y dentro de sus fechas. Las fechas se
/// guardan como las de las promociones: startDate a las 00:00 del primer día
/// y endDate a las 00:00 del día siguiente al último (límite exclusivo).
bool ruleAppliesOn(RewardRule rule, DateTime at) =>
    rule.active &&
    (rule.startDate == null || !at.isBefore(rule.startDate!)) &&
    (rule.endDate == null || at.isBefore(rule.endDate!));

/// Los puntos que da un pedido entregado con [rules], hecho en [at]:
///
/// 1. las reglas de compra, sobre [totalCents] (lo pagado);
/// 2. los extras por producto o categoría, sobre las líneas que no son
///    regalo;
/// 3. la campaña vigente de multiplicador más alto (sin acumular);
/// 4. el multiplicador VIP, si [isVip];
/// 5. el redondeo hacia abajo, una sola vez al final.
///
/// Los hitos y los referidos no cuentan aquí: se dan aparte.
int pointsForOrder({
  required List<RewardRule> rules,
  required List<PointsLine> lines,
  required int totalCents,
  required DateTime at,
  required int vipMultiplierPercent,
  required bool isVip,
}) {
  final current = [
    for (final rule in rules)
      if (ruleAppliesOn(rule, at)) rule,
  ];
  var base = 0;
  var campaignPercent = 100;
  for (final rule in current) {
    switch (rule.type) {
      case RewardRuleType.purchase:
        base += _purchasePoints(rule, totalCents);
      case RewardRuleType.productBonus:
        base += _bonusPoints(rule, [
          for (final line in lines)
            if (!line.isGift && line.productId == rule.productId) line,
        ]);
      case RewardRuleType.categoryBonus:
        base += _bonusPoints(rule, [
          for (final line in lines)
            if (!line.isGift && line.categoryId == rule.categoryId) line,
        ]);
      case RewardRuleType.campaign:
        final percent = rule.multiplierPercent ?? 100;
        if (percent > campaignPercent) campaignPercent = percent;
      case RewardRuleType.milestone:
      case RewardRuleType.referral:
        break;
    }
  }
  final vipPercent = isVip ? vipMultiplierPercent : 100;
  return base * campaignPercent * vipPercent ~/ (100 * 100);
}

/// X puntos por cada S/ Y del total, si llega a la compra mínima.
int _purchasePoints(RewardRule rule, int totalCents) {
  final step = rule.stepCents;
  final points = rule.pointsPerStep;
  if (step == null || step <= 0 || points == null) return 0;
  if (totalCents < (rule.minPurchaseCents ?? 0)) return 0;
  return totalCents ~/ step * points;
}

/// Puntos por unidad o, si no, X puntos por cada S/ Y de esas líneas.
int _bonusPoints(RewardRule rule, List<PointsLine> lines) {
  if (rule.pointsPerUnit case final perUnit?) {
    return perUnit * lines.fold(0, (sum, line) => sum + line.quantity);
  }
  final step = rule.stepCents;
  final points = rule.pointsPerStep;
  if (step == null || step <= 0 || points == null) return 0;
  final total = lines.fold(0, (sum, line) => sum + line.lineTotalCents);
  return total ~/ step * points;
}
