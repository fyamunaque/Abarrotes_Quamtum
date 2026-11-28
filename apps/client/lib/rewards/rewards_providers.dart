import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../common/page_list.dart';
import '../session/session.dart';
import '../session/session_provider.dart';
import 'rewards.dart';
import 'rewards_repository.dart';

/// Las recompensas desde el servidor. Los tests lo reemplazan por uno en
/// memoria.
final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => HttpRewardsRepository(ref.watch(authedApiProvider)),
);

/// Las recompensas de la cuenta abierta; sin cuenta, null. Se vuelven a
/// pedir al cambiar de cuenta y cada vez que se abre una pantalla que las
/// muestra: un pedido entregado cambia el saldo.
final rewardsMeProvider =
    AsyncNotifierProvider.autoDispose<RewardsMeNotifier, RewardsMe?>(
      RewardsMeNotifier.new,
    );

class RewardsMeNotifier extends AsyncNotifier<RewardsMe?> {
  @override
  Future<RewardsMe?> build() async {
    final signedIn = ref.watch(
      sessionProvider.select((session) => session is SignedIn),
    );
    if (!signedIn) return null;
    return ref.read(rewardsRepositoryProvider).me();
  }

  /// Guarda quién invitó a la cuenta. Si falla, `ApiFailure` con el motivo
  /// ("Ese código no existe") y todo queda igual.
  Future<RewardsMe> setReferrer(String code) async {
    final me = await ref.read(rewardsRepositoryProvider).setReferrer(code);
    state = AsyncData(me);
    return me;
  }

  /// Canjea el premio [itemId] y devuelve el vale. Ya canjeado, se vuelven
  /// a pedir el saldo, el catálogo (lo que falta para cada premio), los
  /// vales y el historial. Si falla, `ApiFailure` con el motivo ("No te
  /// alcanzan los puntos: te faltan 70") y todo queda igual.
  Future<RewardVoucher> redeem(String itemId) async {
    final repository = ref.read(rewardsRepositoryProvider);
    final voucher = await repository.redeem(itemId);
    ref
      ..invalidate(rewardCatalogProvider)
      ..invalidate(myVouchersProvider)
      ..invalidate(rewardEntriesProvider);
    state = AsyncData(await repository.me());
    return voucher;
  }
}

/// Los premios que la cuenta abierta puede ver hoy; sin cuenta, ninguno.
final rewardCatalogProvider =
    FutureProvider.autoDispose<List<RewardCatalogItem>>((ref) async {
      if (ref.watch(sessionProvider) is! SignedIn) return const [];
      return ref.read(rewardsRepositoryProvider).catalog();
    });

/// Los vales de la cuenta abierta (los disponibles primero); sin cuenta,
/// ninguno.
final myVouchersProvider = FutureProvider.autoDispose<List<RewardVoucher>>((
  ref,
) async {
  if (ref.watch(sessionProvider) is! SignedIn) return const [];
  return ref.read(rewardsRepositoryProvider).vouchers();
});

/// El historial de puntos de la cuenta abierta, de a 20, con "Ver más".
final rewardEntriesProvider =
    AsyncNotifierProvider.autoDispose<
      RewardEntriesNotifier,
      PageList<RewardEntry>
    >(RewardEntriesNotifier.new);

class RewardEntriesNotifier extends AsyncNotifier<PageList<RewardEntry>> {
  int _page = 1;

  @override
  Future<PageList<RewardEntry>> build() {
    _page = 1;
    // Sin cuenta, espera: /recompensas sin cuenta ni llega aquí (el guard
    // manda al ingreso), y al abrir sesión este provider se reconstruye.
    if (ref.watch(sessionProvider) is! SignedIn) {
      return Completer<PageList<RewardEntry>>().future;
    }
    return ref.read(rewardsRepositoryProvider).entries();
  }

  /// Agrega la página siguiente al final. Si falla, la lista queda como
  /// estaba y el error sale de aquí.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.withLoadingMore());
    try {
      final next = await ref
          .read(rewardsRepositoryProvider)
          .entries(page: _page + 1);
      _page++;
      state = AsyncData(current.append(next));
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}
