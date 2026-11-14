import '../common/api_client.dart';
import '../common/page_list.dart';
import 'rewards.dart';

/// Las recompensas de la cuenta. Las rutas piden el ID token de Firebase.
/// Los errores salen como `ApiFailure` con el mensaje del servidor (p. ej.
/// "Ese código no existe").
abstract interface class RewardsRepository {
  /// El saldo, cuándo vence y el código para invitar.
  Future<RewardsMe> me();

  /// El historial, el más nuevo primero, de a 20.
  Future<PageList<RewardEntry>> entries({int page = 1});

  /// Guarda quién la invitó, con su código escrito como sea.
  Future<RewardsMe> setReferrer(String code);

  /// Los premios que se pueden canjear hoy, con lo que le falta para cada
  /// uno.
  Future<List<RewardCatalogItem>> catalog();

  /// Canjea el premio [itemId] y devuelve el vale. Si no se puede, 409 o 403
  /// con el motivo ("No te alcanzan los puntos: te faltan 70").
  Future<RewardVoucher> redeem(String itemId);

  /// Sus vales: los disponibles primero, el que vence antes arriba.
  Future<List<RewardVoucher>> vouchers();
}

/// [RewardsRepository] contra `/rewards/me` y sus subrutas.
class HttpRewardsRepository implements RewardsRepository {
  HttpRewardsRepository(this._api);

  final AuthedApi _api;

  @override
  Future<RewardsMe> me() async {
    final json = await _api.get(
      '/rewards/me',
      fallback: 'No se pudieron cargar tus recompensas.',
    );
    return decodeResponse(() => RewardsMe.fromJson(json));
  }

  @override
  Future<PageList<RewardEntry>> entries({int page = 1}) async {
    final json = await _api.get(
      '/rewards/me/entries',
      query: {'page': '$page'},
      fallback: 'No se pudo cargar tu historial de puntos.',
    );
    return decodeResponse(() => decodePage(json, RewardEntry.fromJson));
  }

  @override
  Future<RewardsMe> setReferrer(String code) async {
    final json = await _api.post('/rewards/me/referrer', {
      'code': code.trim(),
    }, fallback: 'No se pudo guardar el código.');
    return decodeResponse(() => RewardsMe.fromJson(json));
  }

  @override
  Future<List<RewardCatalogItem>> catalog() async {
    final json = await _api.get(
      '/rewards/catalog',
      fallback: 'No se pudieron cargar los premios.',
    );
    return decodeResponse(
      () => [
        for (final item in json as List<Object?>)
          RewardCatalogItem.fromJson(item),
      ],
    );
  }

  @override
  Future<RewardVoucher> redeem(String itemId) async {
    final json = await _api.post(
      '/rewards/catalog/${Uri.encodeComponent(itemId)}/redeem',
      null,
      fallback: 'No se pudo canjear el premio.',
    );
    return decodeResponse(() => RewardVoucher.fromJson(json));
  }

  @override
  Future<List<RewardVoucher>> vouchers() async {
    final json = await _api.get(
      '/rewards/me/vouchers',
      fallback: 'No se pudieron cargar tus vales.',
    );
    return decodeResponse(
      () => [
        for (final voucher in json as List<Object?>)
          RewardVoucher.fromJson(voucher),
      ],
    );
  }
}
