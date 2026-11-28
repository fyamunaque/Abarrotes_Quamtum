import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/money.dart';
import '../common/store_time.dart';
import '../generated/protocol.dart';

/// Los campos que valen en cualquier regla.
const _commonFields = {'name', 'active', 'startDate', 'endDate'};

/// Los campos que acepta una regla de [type] (en la API, los montos como
/// soles: `step` y `minPurchase`). Los de otro tipo son 400.
Set<String> ruleFields(RewardRuleType type) => {
  ..._commonFields,
  ...switch (type) {
    RewardRuleType.purchase => {'pointsPerStep', 'step', 'minPurchase'},
    RewardRuleType.productBonus => {
      'productId',
      'pointsPerUnit',
      'pointsPerStep',
      'step',
    },
    RewardRuleType.categoryBonus => {
      'categoryId',
      'pointsPerUnit',
      'pointsPerStep',
      'step',
    },
    RewardRuleType.campaign => {'multiplierPercent'},
    RewardRuleType.milestone => {'milestone', 'points'},
    RewardRuleType.referral => {'inviterPoints', 'inviteePoints'},
  },
};

/// El tipo de una regla nueva, del campo `type` de [json]; 400 si falta o no
/// existe.
RewardRuleType readRuleType(Object? json) {
  final name = json is Map<String, Object?> ? json['type'] : null;
  return RewardRuleType.values.asNameMap()[name] ??
      (throw ApiException.badRequest([
        'type debe ser ${RewardRuleType.values.map((t) => t.name).join(', ')}',
      ]));
}

/// La regla que describe [json]: una nueva de [type] o, con [current], los
/// cambios a esa (lo que no viene queda igual; un campo opcional en null se
/// borra). Revisa los campos de su tipo y la regla completa, y junta los
/// errores en un 400.
RewardRule readRule(
  Object? json,
  RewardRuleType type, {
  RewardRule? current,
}) {
  final creating = current == null;
  final body = InputReader.body(
    json,
    allowed: {...ruleFields(type), if (creating) 'type'},
  );
  final map = json is Map<String, Object?> ? json : const <String, Object?>{};
  bool cleared(String field) => map.containsKey(field) && map[field] == null;

  final name = body.text('name', maxLength: 60, required: creating);
  final active = body.boolean('active', required: false);
  final startDay = cleared('startDate')
      ? null
      : body.day('startDate', required: false);
  final endDay = cleared('endDate')
      ? null
      : body.day('endDate', required: false);
  int? count(String field, {int min = 1}) => body.integer(
    field,
    min: min,
    max: 100000,
    required: false,
    nullable: true,
  );
  final pointsPerStep = count('pointsPerStep');
  final stepCents = body.cents(
    'step',
    minCents: 100,
    required: false,
    nullable: true,
  );
  final minPurchaseCents = body.cents(
    'minPurchase',
    minCents: 0,
    required: false,
    nullable: true,
  );
  final productId = cleared('productId')
      ? null
      : body.uuid('productId', required: false);
  final categoryId = cleared('categoryId')
      ? null
      : body.uuid('categoryId', required: false);
  final pointsPerUnit = count('pointsPerUnit');
  final multiplierPercent = body.integer(
    'multiplierPercent',
    min: 101,
    max: 1000,
    required: false,
    nullable: true,
  );
  final milestone = body.oneOf(
    'milestone',
    RewardMilestone.values,
    required: false,
  );
  final points = count('points');
  final inviterPoints = count('inviterPoints', min: 0);
  final inviteePoints = count('inviteePoints', min: 0);
  body.check();

  var rule = current ?? RewardRule(name: name ?? '', type: type);
  T? pick<T>(String field, T? read, T? old) =>
      map.containsKey(field) ? read : old;
  rule = rule.copyWith(
    name: name ?? rule.name,
    active: active ?? rule.active,
    startDate: map.containsKey('startDate')
        ? (startDay == null ? null : storeDayStart(startDay))
        : rule.startDate,
    endDate: map.containsKey('endDate')
        ? (endDay == null ? null : storeDayStart(addDays(endDay, 1)))
        : rule.endDate,
    pointsPerStep: pick('pointsPerStep', pointsPerStep, rule.pointsPerStep),
    stepCents: pick('step', stepCents, rule.stepCents),
    minPurchaseCents: pick(
      'minPurchase',
      minPurchaseCents,
      rule.minPurchaseCents,
    ),
    productId: pick('productId', productId, rule.productId),
    categoryId: pick('categoryId', categoryId, rule.categoryId),
    pointsPerUnit: pick('pointsPerUnit', pointsPerUnit, rule.pointsPerUnit),
    multiplierPercent: pick(
      'multiplierPercent',
      multiplierPercent,
      rule.multiplierPercent,
    ),
    milestone: pick('milestone', milestone, rule.milestone),
    points: pick('points', points, rule.points),
    inviterPoints: pick('inviterPoints', inviterPoints, rule.inviterPoints),
    inviteePoints: pick('inviteePoints', inviteePoints, rule.inviteePoints),
  );

  final problems = ruleProblems(rule);
  if (problems.isNotEmpty) throw ApiException.badRequest(problems);
  return rule;
}

/// Lo que le falta o le sobra a [rule] completa para su tipo.
List<String> ruleProblems(RewardRule rule) {
  final byAmount = rule.pointsPerStep != null && rule.stepCents != null;
  final halfAmount = (rule.pointsPerStep == null) != (rule.stepCents == null);
  return [
    if (rule.startDate != null &&
        rule.endDate != null &&
        !rule.endDate!.isAfter(rule.startDate!))
      'endDate no puede ser anterior a startDate',
    ...switch (rule.type) {
      RewardRuleType.purchase => [
        if (!byAmount) 'Una regla de compra pide pointsPerStep y step',
      ],
      RewardRuleType.productBonus || RewardRuleType.categoryBonus => [
        if (rule.type == RewardRuleType.productBonus && rule.productId == null)
          'Falta el producto (productId)',
        if (rule.type == RewardRuleType.categoryBonus &&
            rule.categoryId == null)
          'Falta la categoría (categoryId)',
        if (halfAmount || (rule.pointsPerUnit != null) == byAmount)
          'Un extra va por unidad (pointsPerUnit) o por monto (pointsPerStep '
              'y step), no los dos',
      ],
      RewardRuleType.campaign => [
        if (rule.multiplierPercent == null ||
            rule.startDate == null ||
            rule.endDate == null)
          'Una campaña pide multiplierPercent, startDate y endDate',
      ],
      RewardRuleType.milestone => [
        if (rule.milestone == null || rule.points == null)
          'Un hito pide milestone y points',
      ],
      RewardRuleType.referral => [
        if ((rule.inviterPoints ?? 0) <= 0 && (rule.inviteePoints ?? 0) <= 0)
          'Un referido pide inviterPoints o inviteePoints',
      ],
    },
  ];
}

/// Como lo lee el panel: las fechas como días de la tienda (ambos
/// incluidos), los montos en soles y si ya dio puntos ([used]: no se puede
/// borrar).
Map<String, Object?> rewardRuleJson(RewardRule rule, {bool used = false}) => {
  'id': rule.id.toString(),
  'name': rule.name,
  'type': rule.type.name,
  'active': rule.active,
  'startDate': rule.startDate == null ? null : storeDay(rule.startDate!),
  'endDate': rule.endDate == null ? null : addDays(storeDay(rule.endDate!), -1),
  'pointsPerStep': rule.pointsPerStep,
  'step': rule.stepCents == null ? null : formatMoney(rule.stepCents!),
  'minPurchase': rule.minPurchaseCents == null
      ? null
      : formatMoney(rule.minPurchaseCents!),
  'productId': rule.productId?.toString(),
  'productName': rule.product?.name,
  'categoryId': rule.categoryId?.toString(),
  'categoryName': rule.category?.name,
  'pointsPerUnit': rule.pointsPerUnit,
  'multiplierPercent': rule.multiplierPercent,
  'milestone': rule.milestone?.name,
  'points': rule.points,
  'inviterPoints': rule.inviterPoints,
  'inviteePoints': rule.inviteePoints,
  'used': used,
};
