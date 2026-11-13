import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/admin/rewards/admin_rewards.dart';
import 'package:neils/admin/rewards/admin_rewards_repository.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/session/staff_permission.dart';

/// Las recompensas del panel contra el JSON de apps/server
/// (`rewards/rewards_routes.dart`), con un cliente HTTP simulado.
void main() {
  late List<http.Request> sent;

  HttpAdminRewardsRepository repository(
    Object? Function(http.Request) respond, {
    int status = 200,
  }) {
    sent = [];
    return HttpAdminRewardsRepository(
      AuthedApi(
        ApiClient(
          MockClient((request) async {
            sent.add(request);
            return http.Response.bytes(
              utf8.encode(jsonEncode(respond(request))),
              status,
              headers: {'content-type': 'application/json'},
            );
          }),
          baseUrl: Uri.parse('http://api.pe'),
        ),
        () async => 'token-staff',
      ),
    );
  }

  Object? body(int i) => jsonDecode(sent[i].body);

  const purchaseJson = {
    'id': 'r1',
    'name': '10 puntos por cada S/ 100',
    'type': 'purchase',
    'active': true,
    'startDate': null,
    'endDate': null,
    'pointsPerStep': 10,
    'step': '100',
    'minPurchase': '50',
    'productId': null,
    'productName': null,
    'categoryId': null,
    'categoryName': null,
    'pointsPerUnit': null,
    'multiplierPercent': null,
    'milestone': null,
    'points': null,
    'inviterPoints': null,
    'inviteePoints': null,
    'used': false,
  };

  test('los tres permisos de recompensas', () {
    expect(
      StaffPermission.fromKeys([
        'rewards.view',
        'rewards.deliver',
        'rewards.manage',
      ]),
      {
        StaffPermission.rewardsView,
        StaffPermission.rewardsDeliver,
        StaffPermission.rewardsManage,
      },
    );
    expect(StaffPermission.rewardsManage.area, PermissionArea.rewards);
    expect(StaffPermission.rewardsManage.requires, StaffPermission.rewardsView);
  });

  test('la configuración: leer y guardar (null es "nunca vence")', () async {
    const settings = {
      'enabled': true,
      'inactivityMonths': null,
      'vipMultiplierPercent': 150,
      'pointsName': 'puntos',
    };
    final repo = repository((_) => settings);

    final read = await repo.settings();
    await repo.saveSettings(read);

    expect(read.inactivityMonths, isNull);
    expect(read.vipMultiplierPercent, 150);
    expect(sent.map((r) => (r.method, r.url.path)), [
      ('GET', '/rewards/settings'),
      ('PATCH', '/rewards/settings'),
    ]);
    expect(body(1), settings);
  });

  test('las reglas: leer, crear, editar y borrar', () async {
    final repo = repository(
      (request) => request.method == 'GET'
          ? [purchaseJson]
          : request.method == 'DELETE'
          ? null
          : purchaseJson,
    );

    final [rule] = await repo.rules();
    expect(rule.type, RewardRuleType.purchase);
    expect((rule.pointsPerStep, rule.stepCents), (10, 10000));
    expect(rule.minPurchaseCents, 5000);

    await repo.createRule(
      const AdminRewardRule(
        name: 'Arroz +5',
        type: RewardRuleType.productBonus,
        productId: 'p-arroz',
        pointsPerUnit: 5,
      ),
    );
    await repo.updateRule(rule.copyWith(minPurchaseCents: null));
    await repo.deleteRule('r1');

    expect(sent.map((r) => (r.method, r.url.path)), [
      ('GET', '/rewards/rules'),
      ('POST', '/rewards/rules'),
      ('PATCH', '/rewards/rules/r1'),
      ('DELETE', '/rewards/rules/r1'),
    ]);
    // Solo los campos de su tipo; los montos, como número.
    expect(body(1), {
      'name': 'Arroz +5',
      'type': 'productBonus',
      'active': true,
      'startDate': null,
      'endDate': null,
      'productId': 'p-arroz',
      'pointsPerUnit': 5,
      'pointsPerStep': null,
      'step': null,
    });
    // Al editar no va el tipo; el mínimo borrado va en null.
    expect(body(2), {
      'name': '10 puntos por cada S/ 100',
      'active': true,
      'startDate': null,
      'endDate': null,
      'pointsPerStep': 10,
      'step': 100,
      'minPurchase': null,
    });
  });

  test('los clientes, uno, el ajuste y el resumen', () async {
    const customer = {
      'userId': 'u-ana',
      'name': 'Ana Quispe',
      'email': 'ana@tienda.pe',
      'balance': 30,
      'expiresAt': null,
      'referralCode': 'ANA23456',
      'entries': [
        {
          'id': 'e1',
          'points': -20,
          'kind': 'adjusted',
          'reason': 'Corrección',
          'orderNumber': null,
          'createdAt': '2026-11-13T15:00:00.000Z',
        },
      ],
    };
    final repo = repository(
      (request) => switch (request.url.path) {
        '/rewards/customers' => {
          'data': [customer],
          'meta': {'total': 1, 'page': 1, 'limit': 20},
        },
        '/rewards/summary' => {
          'earned': 100,
          'redeemed': 30,
          'expired': 10,
          'adjusted': 3,
        },
        _ => customer,
      },
    );

    final list = await repo.customers(search: 'ana');
    final detail = await repo.customer('u-ana');
    await repo.adjust('u-ana', points: -20, reason: 'Corrección');
    final summary = await repo.summary();

    expect(sent[0].url.queryParameters, {'page': '1', 'search': 'ana'});
    expect(list.items.single.balance, 30);
    expect(detail.referralCode, 'ANA23456');
    expect(detail.entries.single.reason, 'Corrección');
    expect(sent[2].url.path, '/rewards/customers/u-ana/adjustments');
    expect(body(2), {'points': -20, 'reason': 'Corrección'});
    expect(
      (summary.earned, summary.redeemed, summary.expired, summary.adjusted),
      (100, 30, 10, 3),
    );
  });
}
