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
}
