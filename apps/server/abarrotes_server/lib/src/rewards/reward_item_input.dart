import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/money.dart';
import '../common/store_time.dart';
import '../generated/protocol.dart';
import 'reward_item_images.dart';

/// Los campos que valen en cualquier premio.
const _commonFields = {
  'name',
  'description',
  'imageUrl',
  'pointsCost',
  'active',
  'startDate',
  'endDate',
  'stock',
  'perCustomerLimit',
  'vipOnly',
  'voucherValidityDays',
};

/// Los campos que acepta un premio de [type] (en la API, los montos como
/// soles: `amount`, `maxDiscount` y `minPurchase`). Los de otro tipo son 400.
Set<String> itemFields(RewardItemType type) => {
  ..._commonFields,
  ...switch (type) {
    RewardItemType.discountFixed => {'amount', 'minPurchase'},
    RewardItemType.discountPercent => {
      'percent',
      'maxDiscount',
      'minPurchase',
    },
    RewardItemType.freeProduct => {'productId', 'quantity'},
    RewardItemType.inStorePrize => <String>{},
  },
};

/// El tipo de un premio nuevo, del campo `type` de [json]; 400 si falta o no
/// existe.
RewardItemType readItemType(Object? json) {
  final name = json is Map<String, Object?> ? json['type'] : null;
  return RewardItemType.values.asNameMap()[name] ??
      (throw ApiException.badRequest([
        'type debe ser ${RewardItemType.values.map((t) => t.name).join(', ')}',
      ]));
}

/// El premio que describe [json]: uno nuevo de [type] o, con [current], los
/// cambios a ese (lo que no viene queda igual; un campo opcional en null se
/// borra). Revisa los campos de su tipo y el premio completo, y junta los
/// errores en un 400.
///
/// `imageUrl`, como en las categorías: una URL http(s) externa o la foto
/// subida que el premio ya tiene (el formulario la reenvía); `null` la
/// quita. Al crear no vale una foto subida: se sube después.
RewardItem readItem(Object? json, RewardItemType type, {RewardItem? current}) {
  final creating = current == null;
  final body = InputReader.body(
    json,
    allowed: {...itemFields(type), if (creating) 'type'},
  );
  final map = json is Map<String, Object?> ? json : const <String, Object?>{};
  bool cleared(String field) => map.containsKey(field) && map[field] == null;

  final name = body.text('name', maxLength: 60, required: creating);
  final description = cleared('description')
      ? null
      : body.text('description', maxLength: 200, required: false);
  final imageUrl = body.url(
    'imageUrl',
    maxLength: 2000,
    nullable: true,
    orPathUnder: RewardItemImages.urlPrefix,
  );
  if (RewardItemImages.isStored(imageUrl) && imageUrl != current?.imageUrl) {
    body.reject(
      creating
          ? 'imageUrl tiene que ser una URL http(s): la foto se sube después '
                'de crear el premio'
          : 'Para cambiar la foto, súbela con PUT /rewards/items/:id/image',
    );
  }
  final pointsCost = body.integer(
    'pointsCost',
    min: 1,
    max: 1000000,
    required: creating,
  );
  final active = body.boolean('active', required: false);
  final startDay = cleared('startDate')
      ? null
      : body.day('startDate', required: false);
  final endDay = cleared('endDate')
      ? null
      : body.day('endDate', required: false);
  final amountCents = body.cents(
    'amount',
    minCents: 10,
    required: false,
    nullable: true,
  );
  final percent = body.integer(
    'percent',
    min: 1,
    max: 100,
    required: false,
    nullable: true,
  );
  final maxDiscountCents = body.cents(
    'maxDiscount',
    minCents: 10,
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
  final quantity = body.integer(
    'quantity',
    min: 1,
    max: 20,
    required: false,
    nullable: true,
  );
  final stock = body.integer(
    'stock',
    min: 0,
    max: 1000000,
    required: false,
    nullable: true,
  );
  final perCustomerLimit = body.integer(
    'perCustomerLimit',
    min: 1,
    max: 1000,
    required: false,
    nullable: true,
  );
  final vipOnly = body.boolean('vipOnly', required: false);
  final validityDays = body.integer(
    'voucherValidityDays',
    min: 1,
    max: 365,
    required: creating,
  );
  body.check();

  var item =
      current ??
      RewardItem(
        name: name ?? '',
        type: type,
        pointsCost: pointsCost ?? 1,
        voucherValidityDays: validityDays ?? 1,
      );
  T? pick<T>(String field, T? read, T? old) =>
      map.containsKey(field) ? read : old;
  item = item.copyWith(
    name: name ?? item.name,
    description: pick('description', description, item.description),
    imageUrl: pick('imageUrl', imageUrl, item.imageUrl),
    pointsCost: pointsCost ?? item.pointsCost,
    active: active ?? item.active,
    startDate: map.containsKey('startDate')
        ? (startDay == null ? null : storeDayStart(startDay))
        : item.startDate,
    endDate: map.containsKey('endDate')
        ? (endDay == null ? null : storeDayStart(addDays(endDay, 1)))
        : item.endDate,
    amountCents: pick('amount', amountCents, item.amountCents),
    percent: pick('percent', percent, item.percent),
    maxDiscountCents: pick(
      'maxDiscount',
      maxDiscountCents,
      item.maxDiscountCents,
    ),
    minPurchaseCents: pick(
      'minPurchase',
      minPurchaseCents,
      item.minPurchaseCents,
    ),
    productId: pick('productId', productId, item.productId),
    quantity: pick('quantity', quantity, item.quantity),
    stock: pick('stock', stock, item.stock),
    perCustomerLimit: pick(
      'perCustomerLimit',
      perCustomerLimit,
      item.perCustomerLimit,
    ),
    vipOnly: vipOnly ?? item.vipOnly,
    voucherValidityDays: validityDays ?? item.voucherValidityDays,
  );

  final problems = itemProblems(item);
  if (problems.isNotEmpty) throw ApiException.badRequest(problems);
  return item;
}

/// Lo que le falta a [item] completo para su tipo.
List<String> itemProblems(RewardItem item) => [
  if (item.startDate != null &&
      item.endDate != null &&
      !item.endDate!.isAfter(item.startDate!))
    'endDate no puede ser anterior a startDate',
  ...switch (item.type) {
    RewardItemType.discountFixed => [
      if (item.amountCents == null) 'Un descuento fijo pide amount',
    ],
    RewardItemType.discountPercent => [
      if (item.percent == null) 'Un descuento por porcentaje pide percent',
    ],
    RewardItemType.freeProduct => [
      if (item.productId == null || item.quantity == null)
        'Un producto gratis pide productId y quantity',
    ],
    RewardItemType.inStorePrize => const <String>[],
  },
];

/// Como lo lee el panel: las fechas como días de la tienda (ambos
/// incluidos), los montos en soles y cuántos vales se dieron ([redeemed],
/// sin los anulados).
Map<String, Object?> rewardItemJson(RewardItem item, {int redeemed = 0}) => {
  'id': item.id.toString(),
  'name': item.name,
  'description': item.description,
  'imageUrl': item.imageUrl,
  'type': item.type.name,
  'pointsCost': item.pointsCost,
  'active': item.active,
  'startDate': item.startDate == null ? null : storeDay(item.startDate!),
  'endDate': item.endDate == null ? null : addDays(storeDay(item.endDate!), -1),
  'amount': _money(item.amountCents),
  'percent': item.percent,
  'maxDiscount': _money(item.maxDiscountCents),
  'minPurchase': _money(item.minPurchaseCents),
  'productId': item.productId?.toString(),
  'productName': item.product?.name,
  'quantity': item.quantity,
  'stock': item.stock,
  'perCustomerLimit': item.perCustomerLimit,
  'vipOnly': item.vipOnly,
  'voucherValidityDays': item.voucherValidityDays,
  'redeemed': redeemed,
};

String? _money(int? cents) => cents == null ? null : formatMoney(cents);
