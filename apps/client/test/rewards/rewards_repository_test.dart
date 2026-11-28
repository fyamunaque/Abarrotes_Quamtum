import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/orders/order.dart';
import 'package:neils/orders/quote.dart';
import 'package:neils/rewards/rewards.dart';
import 'package:neils/rewards/rewards_repository.dart';

/// Las recompensas del cliente contra el JSON de apps/server
/// (`rewards/rewards_routes.dart`), con un cliente HTTP simulado.
void main() {
  late List<http.Request> sent;

  HttpRewardsRepository repository(Object? Function(http.Request) respond) {
    sent = [];
    return HttpRewardsRepository(
      AuthedApi(
        ApiClient(
          MockClient((request) async {
            sent.add(request);
            return http.Response.bytes(
              utf8.encode(jsonEncode(respond(request))),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
          baseUrl: Uri.parse('http://api.pe'),
        ),
        () async => 'token-ana',
      ),
    );
  }

  const me = {
    'enabled': true,
    'pointsName': "puntos Neil's",
    'balance': 1250,
    'expiresAt': '2027-03-03T17:00:00.000Z',
    'referralCode': 'K7M2XQ9P',
    'canSetReferrer': true,
    'vipMultiplier': 1.5,
  };

  test('me lee el saldo, el vencimiento y el código', () async {
    final rewards = await repository((_) => me).me();

    expect(sent.single.method, 'GET');
    expect(sent.single.url.path, '/rewards/me');
    expect(sent.single.headers['authorization'], 'Bearer token-ana');
    expect(rewards.enabled, isTrue);
    expect(rewards.pointsName, "puntos Neil's");
    expect(rewards.balance, 1250);
    expect(rewards.expiresAt, DateTime.utc(2027, 3, 3, 17));
    expect(rewards.referralCode, 'K7M2XQ9P');
    expect(rewards.canSetReferrer, isTrue);
    expect(rewards.vipMultiplier, 1.5);
  });

  test('sin vencimiento ni VIP, los dos en null', () async {
    final rewards = await repository(
      (_) => {...me, 'expiresAt': null, 'vipMultiplier': null},
    ).me();

    expect(rewards.expiresAt, isNull);
    expect(rewards.vipMultiplier, isNull);
  });

  test('entries trae una página del historial', () async {
    final page = await repository(
      (_) => {
        'data': [
          {
            'id': 'e2',
            'points': 20,
            'kind': 'earned',
            'reason': null,
            'orderNumber': 1024,
            'createdAt': '2026-11-13T15:00:00.000Z',
          },
          {
            'id': 'e1',
            'points': -10,
            'kind': 'adjusted',
            'reason': 'Corrección',
            'orderNumber': null,
            'createdAt': '2026-11-12T15:00:00.000Z',
          },
        ],
        'meta': {'total': 22, 'page': 2, 'limit': 20},
      },
    ).entries(page: 2);

    expect(sent.single.url.path, '/rewards/me/entries');
    expect(sent.single.url.queryParameters, {'page': '2'});
    expect(page.total, 22);
    final [earned, adjusted] = page.items;
    expect(
      (earned.points, earned.kind, earned.orderNumber),
      (20, RewardEntryKind.earned, 1024),
    );
    expect(
      (adjusted.points, adjusted.kind, adjusted.reason),
      (-10, RewardEntryKind.adjusted, 'Corrección'),
    );
    expect(earned.createdAt, DateTime.utc(2026, 11, 13, 15));
  });

  test('setReferrer manda el código y responde como me', () async {
    final rewards = await repository((_) => {...me, 'canSetReferrer': false})
        .setReferrer('beto2345');

    expect(sent.single.method, 'POST');
    expect(sent.single.url.path, '/rewards/me/referrer');
    expect(jsonDecode(sent.single.body), {'code': 'beto2345'});
    expect(rewards.canSetReferrer, isFalse);
  });

  test('la cotización trae los puntos que ganaría y el pedido los que dio', () {
    final quote = Quote.fromJson({
      'lines': const [],
      'subtotal': '245',
      'discount': '0',
      'total': '245',
      'pointsEstimate': 20,
    });
    final order = Order.fromJson({
      'id': 'pedido-1',
      'status': 'delivered',
      'total': '245',
      'createdAt': '2026-11-13T15:00:00.000Z',
      'items': const [],
      'pointsEarned': 20,
    });

    expect(quote.pointsEstimate, 20);
    expect(quote.forRequest(const []).pointsEstimate, 20);
    expect(order.pointsEarned, 20);
    // Sin el campo (un servidor de antes), 0 y null.
    expect(
      Quote.fromJson({
        'lines': const [],
        'subtotal': '0',
        'discount': '0',
        'total': '0',
      }).pointsEstimate,
      0,
    );
  });
}
