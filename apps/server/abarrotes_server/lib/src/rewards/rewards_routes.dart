import 'package:serverpod/serverpod.dart';

import '../auth/firebase_auth_middleware.dart';
import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/money.dart';
import '../common/pagination.dart';
import '../common/photos.dart';
import '../generated/protocol.dart';
import 'reward_item_images.dart';
import 'reward_item_input.dart';
import 'reward_ledger.dart';
import 'reward_redemptions.dart';
import 'reward_rule_input.dart';
import 'rewards_admin_service.dart';
import 'rewards_service.dart';

/// Las rutas de recompensas: las del cliente (con su cuenta) y las del panel
/// (ver con `rewards.view`; cambiar con `rewards.manage`; buscar y entregar
/// vales con `rewards.deliver`).
List<RouteEntry> rewardsRoutes(
  RewardsService rewards,
  Guards guards, {
  required RewardsAdminService admin,
}) {
  Route view(Route route) => guards.require(Permission.rewardsView, route);
  Route manage(Route route) => guards.require(Permission.rewardsManage, route);
  Route deliver(Route route) =>
      guards.require(Permission.rewardsDeliver, route);

  return [
    (
      '/rewards/me',
      // Su saldo, cuándo vence, su código para invitar y si todavía puede
      // elegir quién lo invitó.
      guards.signedIn(
        ApiRoute(Method.get, (session, request) async {
          InputReader.query(request, allowed: const {}).check();
          final me = await rewards.me(session, request.currentUser);
          return jsonResponse(200, rewardsMeJson(me));
        }),
      ),
    ),
    (
      '/rewards/me/entries',
      // Su historial, el más nuevo primero: `{data, meta}`.
      guards.signedIn(
        ApiRoute(Method.get, (session, request) async {
          final query = InputReader.query(
            request,
            allowed: PageQuery.fields,
          );
          final page = PageQuery.read(query);
          query.check();
          final (rows, total) = await rewards.entries(
            session,
            request.currentUser,
            page,
          );
          return jsonResponse(
            200,
            page.wrap([for (final row in rows) rewardEntryJson(row)], total),
          );
        }),
      ),
    ),
    (
      '/rewards/me/referrer',
      // `{code}`: el código de quien lo invitó (sin espacios, en cualquier
      // forma). Responde como GET /rewards/me.
      guards.signedIn(
        ApiRoute(Method.post, (session, request) async {
          final body = InputReader.body(
            await readJsonBody(request),
            allowed: const {'code'},
          );
          final code = body.text('code', maxLength: 20);
          body.check();
          final me = await rewards.setReferrer(
            session,
            request.currentUser,
            code!,
          );
          return jsonResponse(200, rewardsMeJson(me));
        }),
      ),
    ),
    (
      '/rewards/catalog',
      // Los premios que se pueden canjear hoy, el más barato primero, con lo
      // que le falta al cliente para cada uno.
      guards.signedIn(
        ApiRoute(Method.get, (session, request) async {
          InputReader.query(request, allowed: const {}).check();
          final items = await rewards.catalog(session, request.currentUser);
          return jsonResponse(200, [
            for (final row in items) catalogItemJson(row),
          ]);
        }),
      ),
    ),
    (
      '/rewards/catalog/:id/redeem',
      // Con el correo confirmado, como para pedir. Responde el vale.
      guards.signedIn(
        ApiRoute(Method.post, (session, request) async {
          if (!request.firebaseIdentity.emailVerified) {
            throw const ApiException.forbidden(
              'Confirma tu correo para canjear premios: te enviamos un enlace.',
            );
          }
          final voucher = await rewards.redeem(
            session,
            request.currentUser,
            idParam(request),
          );
          return jsonResponse(201, rewardVoucherJson(voucher));
        }),
      ),
    ),
    (
      '/rewards/me/vouchers',
      // Sus vales: los disponibles primero. Los vencidos se marcan al leer.
      guards.signedIn(
        ApiRoute(Method.get, (session, request) async {
          final query = InputReader.query(request, allowed: const {'status'});
          final status = query.oneOf(
            'status',
            RewardVoucherStatus.values,
            required: false,
          );
          query.check();
          final vouchers = await rewards.vouchers(
            session,
            request.currentUser,
            status: status,
          );
          return jsonResponse(200, [
            for (final voucher in vouchers) rewardVoucherJson(voucher),
          ]);
        }),
      ),
    ),
    (
      '/rewards/settings',
      view(
        ApiRoute(Method.get, (session, request) async {
          return jsonResponse(
            200,
            rewardSettingsJson(await admin.settings(session)),
          );
        }),
      ),
    ),
    (
      '/rewards/settings',
      // Lo que no viene queda igual; inactivityMonths en null: nunca vence.
      manage(
        ApiRoute(Method.patch, (session, request) async {
          final body = InputReader.body(
            await readJsonBody(request),
            allowed: const {
              'enabled',
              'inactivityMonths',
              'vipMultiplierPercent',
              'pointsName',
            },
          );
          final enabled = body.boolean('enabled', required: false);
          final months = body.integer(
            'inactivityMonths',
            min: 1,
            max: 60,
            required: false,
            nullable: true,
          );
          final vip = body.integer(
            'vipMultiplierPercent',
            min: 100,
            max: 500,
            required: false,
          );
          final name = body.text('pointsName', maxLength: 30, required: false);
          body.check();
          final saved = await admin.saveSettings(
            session,
            request.currentUser,
            enabled: enabled,
            inactivityMonths: months,
            clearInactivity: body.has('inactivityMonths') && months == null,
            vipMultiplierPercent: vip,
            pointsName: name,
          );
          return jsonResponse(200, rewardSettingsJson(saved));
        }),
      ),
    ),
    (
      '/rewards/rules',
      view(
        ApiRoute(Method.get, (session, request) async {
          final rules = await admin.rules(session);
          return jsonResponse(200, [
            for (final (rule, used) in rules) rewardRuleJson(rule, used: used),
          ]);
        }),
      ),
    ),
    (
      '/rewards/rules',
      // `type` y los campos de su tipo (ver ruleFields).
      manage(
        ApiRoute(Method.post, (session, request) async {
          final json = await readJsonBody(request);
          final rule = readRule(json, readRuleType(json));
          final (saved, used) = await admin.saveRule(
            session,
            request.currentUser,
            rule,
          );
          return jsonResponse(201, rewardRuleJson(saved, used: used));
        }),
      ),
    ),
    (
      '/rewards/rules/:id',
      // Los campos de su tipo; el tipo no cambia.
      manage(
        ApiRoute(Method.patch, (session, request) async {
          final (current, _) = await admin.ruleWithRelations(
            session,
            idParam(request),
          );
          final rule = readRule(
            await readJsonBody(request),
            current.type,
            current: current,
          );
          final (saved, used) = await admin.saveRule(
            session,
            request.currentUser,
            rule,
          );
          return jsonResponse(200, rewardRuleJson(saved, used: used));
        }),
      ),
    ),
    (
      '/rewards/rules/:id',
      manage(
        ApiRoute(Method.delete, (session, request) async {
          await admin.deleteRule(
            session,
            request.currentUser,
            idParam(request),
          );
          return Response.noContent();
        }),
      ),
    ),
    (
      '/rewards/customers',
      // `search` (nombre o correo) y la página: `{data, meta}`.
      view(
        ApiRoute(Method.get, (session, request) async {
          final query = InputReader.query(
            request,
            allowed: {...PageQuery.fields, 'search'},
          );
          final page = PageQuery.read(query);
          final search = query.text('search', maxLength: 100, required: false);
          query.check();
          final (rows, total) = await admin.customers(
            session,
            page,
            search: search,
          );
          return jsonResponse(
            200,
            page.wrap([for (final row in rows) customerPointsJson(row)], total),
          );
        }),
      ),
    ),
    (
      '/rewards/customers/:userId',
      view(
        ApiRoute(Method.get, (session, request) async {
          final customer = await admin.customer(session, _userIdParam(request));
          return jsonResponse(200, customerRewardsJson(customer));
        }),
      ),
    ),
    (
      '/rewards/customers/:userId/adjustments',
      // `{points, reason}`: dar (o quitar, en negativo) puntos con motivo.
      manage(
        ApiRoute(Method.post, (session, request) async {
          final body = InputReader.body(
            await readJsonBody(request),
            allowed: const {'points', 'reason'},
          );
          final points = body.integer('points', min: -100000, max: 100000);
          final reason = body.text('reason', maxLength: 200);
          if (points == 0) body.reject('points no puede ser 0');
          if (reason != null && reason.length < 5) {
            body.reject('reason debe tener al menos 5 caracteres');
          }
          body.check();
          final customer = await admin.adjust(
            session,
            request.currentUser,
            _userIdParam(request),
            points: points!,
            reason: reason!,
          );
          return jsonResponse(200, customerRewardsJson(customer));
        }),
      ),
    ),
    (
      '/rewards/summary',
      view(
        ApiRoute(Method.get, (session, request) async {
          final summary = await admin.summary(session);
          return jsonResponse(200, {
            'earned': summary.earned,
            'redeemed': summary.redeemed,
            'expired': summary.expired,
            'adjusted': summary.adjusted,
            'refunded': summary.refunded,
            'availableVouchers': summary.availableVouchers,
            'topItems': [
              for (final item in summary.topItems)
                {
                  'id': item.id.toString(),
                  'name': item.name,
                  'redeemed': item.redeemed,
                },
            ],
          });
        }),
      ),
    ),
    (
      '/rewards/items',
      // El catálogo, los más nuevos primero, con los vales dados de cada uno.
      view(
        ApiRoute(Method.get, (session, request) async {
          final items = await admin.items.items(session);
          return jsonResponse(200, [
            for (final (item, redeemed) in items)
              rewardItemJson(item, redeemed: redeemed),
          ]);
        }),
      ),
    ),
    (
      '/rewards/items',
      // `type` y los campos de su tipo (ver "Recompensas"); un campo de otro
      // tipo es 400. Los montos llegan como número.
      manage(
        ApiRoute(Method.post, (session, request) async {
          final json = await readJsonBody(request);
          final item = readItem(json, readItemType(json));
          final (saved, redeemed) = await admin.items.save(
            session,
            request.currentUser,
            item,
          );
          return jsonResponse(201, rewardItemJson(saved, redeemed: redeemed));
        }),
      ),
    ),
    (
      '/rewards/items/:id',
      // Los campos de su tipo (el tipo no cambia); un campo opcional en
      // null se borra.
      manage(
        ApiRoute(Method.patch, (session, request) async {
          final (current, _) = await admin.items.item(
            session,
            idParam(request),
          );
          final item = readItem(
            await readJsonBody(request),
            current.type,
            current: current,
          );
          final (saved, redeemed) = await admin.items.save(
            session,
            request.currentUser,
            item,
            previousImageUrl: current.imageUrl,
          );
          return jsonResponse(200, rewardItemJson(saved, redeemed: redeemed));
        }),
      ),
    ),
    (
      '/rewards/items/:id/image',
      // La foto, tal cual (sin JSON): JPEG, PNG o WebP. Se guarda procesada
      // y reemplaza a la que tenía.
      manage(
        ApiRoute(Method.put, (session, request) async {
          final photo = admin.items.processImage(await readPhotoBody(request));
          final (item, redeemed) = await admin.items.setImage(
            session,
            idParam(request),
            photo,
          );
          return jsonResponse(200, rewardItemJson(item, redeemed: redeemed));
        }),
      ),
    ),
    (
      '/rewards/items/:id/image',
      manage(
        ApiRoute(Method.delete, (session, request) async {
          final (item, redeemed) = await admin.items.removeImage(
            session,
            idParam(request),
          );
          return jsonResponse(200, rewardItemJson(item, redeemed: redeemed));
        }),
      ),
    ),
    (
      '${RewardItemImages.urlPrefix}:itemId/:file',
      // Pública, como el catálogo de la tienda. Cada foto subida tiene un
      // nombre nuevo: el navegador la guarda en caché para siempre.
      ApiRoute(Method.get, (session, request) async {
        final photo = await admin.items.image(
          session,
          request.rawPathParameters[#itemId] ?? '',
          request.rawPathParameters[#file] ?? '',
        );
        if (photo == null) throw const ApiException(404, 'Foto no encontrada');
        return Response.ok(
          body: Body.fromData(photo, mimeType: MimeType.parse('image/jpeg')),
          headers: Headers.build((headers) {
            headers['Cache-Control'] = const [
              'public, max-age=31536000, immutable',
            ];
          }),
        );
      }),
    ),
    (
      '/rewards/vouchers/by-code/:code',
      // El código como lo dicta el cliente: sin importar espacios ni
      // mayúsculas. Con el premio, el estado y el cliente.
      deliver(
        ApiRoute(Method.get, (session, request) async {
          final code = Uri.decodeComponent(
            request.rawPathParameters[#code] ?? '',
          );
          final voucher = await admin.vouchers.byCode(session, code);
          return jsonResponse(200, adminVoucherJson(voucher));
        }),
      ),
    ),
    (
      '/rewards/vouchers/:id/deliver',
      // Solo un premio en tienda disponible; 400 si es de un pedido y 409 si
      // ya se usó, se anuló o venció. Queda en la bitácora.
      deliver(
        ApiRoute(Method.post, (session, request) async {
          final voucher = await admin.vouchers.deliver(
            session,
            request.currentUser,
            idParam(request),
          );
          return jsonResponse(200, adminVoucherJson(voucher));
        }),
      ),
    ),
    (
      '/rewards/vouchers/:id/cancel',
      // `{reason}` de 5 a 200 caracteres. Solo un vale disponible: sus
      // puntos vuelven. Queda en la bitácora.
      manage(
        ApiRoute(Method.post, (session, request) async {
          final body = InputReader.body(
            await readJsonBody(request),
            allowed: const {'reason'},
          );
          final reason = body.text('reason', maxLength: 200);
          if (reason != null && reason.length < 5) {
            body.reject('reason debe tener al menos 5 caracteres');
          }
          body.check();
          final voucher = await admin.vouchers.cancel(
            session,
            request.currentUser,
            idParam(request),
            reason: reason!,
          );
          return jsonResponse(200, adminVoucherJson(voucher));
        }),
      ),
    ),
  ];
}

UuidValue _userIdParam(Request request) =>
    parseUuid(request.rawPathParameters[#userId]) ??
    (throw const ApiException.badRequest('El id del cliente debe ser un UUID'));

/// Como lo lee la app (`RewardsMe.fromJson`). `vipMultiplier` solo si es
/// VIP y el multiplicador cambia algo (1.5).
Map<String, Object?> rewardsMeJson(RewardsMe me) => {
  'enabled': me.settings.enabled,
  'pointsName': me.settings.pointsName,
  'balance': me.account.balance,
  'expiresAt': me.expiresAt?.toUtc().toIso8601String(),
  'referralCode': me.account.referralCode,
  'canSetReferrer': me.canSetReferrer,
  'vipMultiplier': me.isVip ? me.settings.vipMultiplierPercent / 100 : null,
};

Map<String, Object?> rewardEntryJson(RewardEntryRow row) => {
  'id': row.entry.id.toString(),
  'points': row.entry.points,
  'kind': row.entry.kind.name,
  'reason': row.entry.reason,
  'orderNumber': row.orderNumber,
  'createdAt': row.entry.createdAt.toUtc().toIso8601String(),
};

/// Un premio del catálogo, como lo lee la app (`RewardCatalogItem`).
Map<String, Object?> catalogItemJson(CatalogItem row) => {
  'id': row.item.id.toString(),
  'name': row.item.name,
  'description': row.item.description,
  'imageUrl': row.item.imageUrl,
  'type': row.item.type.name,
  'pointsCost': row.item.pointsCost,
  'missingPoints': row.missingPoints,
  'soldOut': row.soldOut,
  'vipOnly': row.item.vipOnly,
  'available': row.available,
};

/// Un vale, como lo lee la app (`RewardVoucher`). Los montos, como texto.
Map<String, Object?> rewardVoucherJson(RewardVoucher voucher) => {
  'id': voucher.id.toString(),
  'code': voucher.code,
  'name': voucher.name,
  'type': voucher.type.name,
  'amount': _money(voucher.amountCents),
  'percent': voucher.percent,
  'maxDiscount': _money(voucher.maxDiscountCents),
  'minPurchase': _money(voucher.minPurchaseCents),
  'productId': voucher.productId?.toString(),
  'quantity': voucher.quantity,
  'pointsSpent': voucher.pointsSpent,
  'status': voucher.status.name,
  'createdAt': voucher.createdAt.toUtc().toIso8601String(),
  'expiresAt': voucher.expiresAt.toUtc().toIso8601String(),
  'usedAt': voucher.usedAt?.toUtc().toIso8601String(),
};

String? _money(int? cents) => cents == null ? null : formatMoney(cents);

Map<String, Object?> rewardSettingsJson(RewardSettings settings) => {
  'enabled': settings.enabled,
  'inactivityMonths': settings.inactivityMonths,
  'vipMultiplierPercent': settings.vipMultiplierPercent,
  'pointsName': settings.pointsName,
};

Map<String, Object?> customerPointsJson(CustomerPoints row) => {
  'userId': row.user.id.toString(),
  'name': row.user.name,
  'email': row.user.email,
  'balance': row.balance,
  'expiresAt': row.expiresAt?.toUtc().toIso8601String(),
};

Map<String, Object?> customerRewardsJson(CustomerRewards customer) => {
  'userId': customer.user.id.toString(),
  'name': customer.user.name,
  'email': customer.user.email,
  'balance': customer.account.balance,
  'expiresAt': customer.expiresAt?.toUtc().toIso8601String(),
  'referralCode': customer.account.referralCode,
  'entries': [for (final row in customer.entries) rewardEntryJson(row)],
  'vouchers': [
    for (final voucher in customer.vouchers) adminVoucherJson(voucher),
  ],
};

/// Un vale, para el panel: como lo ve el cliente, más el pedido que lo
/// usó, quién lo entregó, por qué se anuló y, si se cargó, el cliente.
Map<String, Object?> adminVoucherJson(RewardVoucher voucher) => {
  ...rewardVoucherJson(voucher),
  'orderId': voucher.orderId?.toString(),
  'deliveredByEmail': voucher.deliveredByEmail,
  'cancelReason': voucher.cancelReason,
  'customer': switch (voucher.user) {
    final user? => {
      'id': user.id.toString(),
      'name': user.name,
      'email': user.email,
    },
    null => null,
  },
};
