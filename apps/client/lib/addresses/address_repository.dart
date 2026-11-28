import '../common/api_client.dart';
import 'address.dart';

/// Las direcciones guardadas de la cuenta. Las rutas piden el ID token de
/// Firebase. Los errores salen como `ApiFailure` con el mensaje del servidor
/// (p. ej. "Ya tienes 10 direcciones: borra una para agregar otra").
abstract interface class AddressRepository {
  /// La principal primero, después las más nuevas.
  Future<List<CustomerAddress>> list();
  Future<CustomerAddress> create(CustomerAddress address);
  Future<CustomerAddress> update(CustomerAddress address);
  Future<CustomerAddress> makeDefault(String id);
  Future<void> delete(String id);
}

/// [AddressRepository] contra `/users/me/addresses`.
class HttpAddressRepository implements AddressRepository {
  HttpAddressRepository(this._api);

  final AuthedApi _api;

  static const _path = '/users/me/addresses';

  String _one(String id) => '$_path/${Uri.encodeComponent(id)}';

  @override
  Future<List<CustomerAddress>> list() async {
    final json = await _api.get(
      _path,
      fallback: 'No se pudieron cargar tus direcciones.',
    );
    return decodeResponse(
      () => [
        for (final address in json as List<Object?>)
          CustomerAddress.fromJson(address),
      ],
    );
  }

  @override
  Future<CustomerAddress> create(CustomerAddress address) async {
    final json = await _api.post(
      _path,
      address.toBody(),
      fallback: 'No se pudo guardar la dirección.',
    );
    return decodeResponse(() => CustomerAddress.fromJson(json));
  }

  @override
  Future<CustomerAddress> update(CustomerAddress address) async {
    final json = await _api.patch(
      _one(address.id!),
      address.toBody(),
      fallback: 'No se pudo guardar la dirección.',
    );
    return decodeResponse(() => CustomerAddress.fromJson(json));
  }

  @override
  Future<CustomerAddress> makeDefault(String id) async {
    final json = await _api.patch(_one(id), {
      'isDefault': true,
    }, fallback: 'No se pudo marcar como principal.');
    return decodeResponse(() => CustomerAddress.fromJson(json));
  }

  @override
  Future<void> delete(String id) =>
      _api.delete(_one(id), fallback: 'No se pudo borrar la dirección.');
}
