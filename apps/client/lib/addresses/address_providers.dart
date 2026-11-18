import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../session/session.dart';
import '../session/session_provider.dart';
import 'address.dart';
import 'address_repository.dart';

/// Las direcciones desde el servidor. Los tests lo reemplazan por uno en
/// memoria.
final addressRepositoryProvider = Provider<AddressRepository>(
  (ref) => HttpAddressRepository(ref.watch(authedApiProvider)),
);

/// Las direcciones guardadas de la cuenta abierta (sin cuenta, ninguna), con
/// guardar, marcar como principal y borrar. Después de cada cambio se vuelve
/// a pedir la lista: el servidor decide cuál queda como principal.
final myAddressesProvider =
    AsyncNotifierProvider.autoDispose<
      MyAddressesNotifier,
      List<CustomerAddress>
    >(MyAddressesNotifier.new);

class MyAddressesNotifier extends AsyncNotifier<List<CustomerAddress>> {
  AddressRepository get _repository => ref.read(addressRepositoryProvider);

  @override
  Future<List<CustomerAddress>> build() async {
    final signedIn = ref.watch(
      sessionProvider.select((session) => session is SignedIn),
    );
    if (!signedIn) return const [];
    return _repository.list();
  }

  /// Crea [address] (sin id) o guarda sus cambios, y devuelve la guardada.
  /// Si falla, `ApiFailure` con el motivo y la lista queda igual.
  Future<CustomerAddress> save(CustomerAddress address) async {
    final saved = address.id == null
        ? await _repository.create(address)
        : await _repository.update(address);
    await _reload();
    return saved;
  }

  Future<void> makeDefault(String id) async {
    await _repository.makeDefault(id);
    await _reload();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await _reload();
  }

  Future<void> _reload() async {
    final list = await _repository.list();
    if (ref.mounted) state = AsyncData(list);
  }
}
