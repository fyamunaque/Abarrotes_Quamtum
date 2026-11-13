import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/pagination.dart';
import 'rewards_service.dart';

/// Las rutas de recompensas: las del cliente (con su cuenta).
List<RouteEntry> rewardsRoutes(RewardsService rewards, Guards guards) => [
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
];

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
