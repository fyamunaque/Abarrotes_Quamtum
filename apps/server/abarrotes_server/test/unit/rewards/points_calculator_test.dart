import 'package:abarrotes_server/src/common/store_time.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/orders/order_events.dart';
import 'package:abarrotes_server/src/rewards/points_calculator.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  final rice = UuidValue.fromString('01a1c000-0000-7000-8000-000000000001');
  final milk = UuidValue.fromString('01a1c000-0000-7000-8000-000000000002');
  final groceries = UuidValue.fromString(
    '01a1c000-0000-7000-8000-0000000000a1',
  );
  final dairy = UuidValue.fromString('01a1c000-0000-7000-8000-0000000000a2');

  // Un pedido del 15 de noviembre, a mediodía en la tienda.
  final at = storeDayStart('2026-11-15').add(const Duration(hours: 12));

  RewardRule purchase({int points = 10, int step = 10000, int? min}) =>
      RewardRule(
        name: 'Compras',
        type: RewardRuleType.purchase,
        pointsPerStep: points,
        stepCents: step,
        minPurchaseCents: min,
      );

  RewardRule campaign(
    int percent, {
    String from = '2026-11-01',
    String to = '2026-11-30',
  }) => RewardRule(
    name: 'Campaña',
    type: RewardRuleType.campaign,
    multiplierPercent: percent,
    startDate: storeDayStart(from),
    endDate: storeDayStart(addDays(to, 1)),
  );

  PointsLine line(
    UuidValue product,
    UuidValue category, {
    int quantity = 1,
    int total = 1000,
    bool gift = false,
  }) => (
    productId: product,
    categoryId: category,
    quantity: quantity,
    lineTotalCents: total,
    isGift: gift,
  );

  int points(
    List<RewardRule> rules, {
    List<PointsLine> lines = const [],
    required int total,
    int vipPercent = 100,
    bool isVip = false,
  }) => pointsForOrder(
    rules: rules,
    lines: lines,
    totalCents: total,
    at: at,
    vipMultiplierPercent: vipPercent,
    isVip: isVip,
  );

  test('10 puntos por cada S/ 100: S/ 245 da 20', () {
    expect(points([purchase()], total: 24500), 20);
  });

  test('bajo la compra mínima no da nada', () {
    expect(points([purchase(min: 5000)], total: 4999), 0);
    expect(points([purchase(min: 5000)], total: 10000), 10);
  });

  test('dos reglas de compra se suman', () {
    expect(
      points([purchase(), purchase(points: 1, step: 1000)], total: 24500),
      20 + 24,
    );
  });

  test(
    'el extra por unidad cuenta solo las líneas del producto, sin regalos',
    () {
      final bonus = RewardRule(
        name: 'Arroz',
        type: RewardRuleType.productBonus,
        productId: rice,
        pointsPerUnit: 5,
      );

      expect(
        points(
          [bonus],
          total: 3000,
          lines: [
            line(rice, groceries, quantity: 3, total: 3000),
            line(rice, groceries, quantity: 1, total: 0, gift: true),
            line(milk, dairy, quantity: 2, total: 800),
          ],
        ),
        15,
      );
    },
  );

  test('el extra por categoría con pointsPerStep sobre esas líneas', () {
    final dairyBonus = RewardRule(
      name: 'Lácteos ×2',
      type: RewardRuleType.categoryBonus,
      categoryId: dairy,
      pointsPerStep: 10,
      stepCents: 10000,
    );

    expect(
      points(
        [purchase(), dairyBonus],
        total: 30000,
        lines: [
          line(milk, dairy, quantity: 10, total: 20000),
          line(rice, groceries, quantity: 2, total: 10000),
        ],
      ),
      30 + 20,
    );
  });

  test('de dos campañas vale la de multiplicador más alto', () {
    expect(
      points([purchase(), campaign(150), campaign(200)], total: 24500),
      40,
    );
  });

  test('la campaña fuera de sus fechas no cuenta', () {
    expect(
      points([
        purchase(),
        campaign(200, from: '2026-12-01', to: '2026-12-31'),
      ], total: 24500),
      20,
    );
    // El último día de la campaña todavía cuenta.
    expect(
      points([
        purchase(),
        campaign(200, from: '2026-11-01', to: '2026-11-15'),
      ], total: 24500),
      40,
    );
  });

  test('el VIP multiplica al final y se redondea hacia abajo', () {
    // 45 puntos × 1,5 = 67,5 → 67.
    expect(
      points(
        [purchase(points: 1, step: 100)],
        total: 4500,
        vipPercent: 150,
        isVip: true,
      ),
      67,
    );
    // Sin ser VIP, el multiplicador no aplica.
    expect(
      points([purchase(points: 1, step: 100)], total: 4500, vipPercent: 150),
      45,
    );
  });

  test('una regla apagada no cuenta', () {
    expect(points([purchase().copyWith(active: false)], total: 24500), 0);
  });

  test('los hitos y referidos no cuentan en el cálculo de compra', () {
    final milestone = RewardRule(
      name: 'Primer pedido',
      type: RewardRuleType.milestone,
      milestone: RewardMilestone.firstOrder,
      points: 50,
    );
    final referral = RewardRule(
      name: 'Referidos',
      type: RewardRuleType.referral,
      inviterPoints: 100,
      inviteePoints: 100,
    );

    expect(points([milestone, referral], total: 24500), 0);
  });

  test('ruleAppliesOn mira el interruptor y las fechas', () {
    expect(ruleAppliesOn(campaign(200), at), isTrue);
    expect(
      ruleAppliesOn(campaign(200).copyWith(active: false), at),
      isFalse,
    );
    expect(
      ruleAppliesOn(campaign(200, from: '2026-11-16', to: '2026-11-30'), at),
      isFalse,
    );
    expect(ruleAppliesOn(purchase(), at), isTrue);
  });
}
