import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth_providers.dart';
import '../../common/page_list.dart';
import '../paged_notifier.dart';
import 'admin_rewards.dart';
import 'admin_rewards_repository.dart';

final adminRewardsRepositoryProvider = Provider<AdminRewardsRepository>(
  (ref) => HttpAdminRewardsRepository(ref.watch(authedApiProvider)),
);

/// La configuración de las recompensas.
final adminRewardSettingsProvider =
    AsyncNotifierProvider.autoDispose<
      AdminRewardSettingsNotifier,
      AdminRewardSettings
    >(AdminRewardSettingsNotifier.new);

class AdminRewardSettingsNotifier extends AsyncNotifier<AdminRewardSettings> {
  @override
  Future<AdminRewardSettings> build() =>
      ref.read(adminRewardsRepositoryProvider).settings();

  /// Guarda [settings]. Si falla, `ApiFailure` y queda la de antes.
  Future<AdminRewardSettings> save(AdminRewardSettings settings) async {
    final saved = await ref
        .read(adminRewardsRepositoryProvider)
        .saveSettings(settings);
    state = AsyncData(saved);
    return saved;
  }
}

/// Las reglas de puntos, las más nuevas primero.
final adminRewardRulesProvider =
    AsyncNotifierProvider.autoDispose<
      AdminRewardRulesNotifier,
      List<AdminRewardRule>
    >(AdminRewardRulesNotifier.new);

class AdminRewardRulesNotifier extends AsyncNotifier<List<AdminRewardRule>> {
  @override
  Future<List<AdminRewardRule>> build() =>
      ref.read(adminRewardsRepositoryProvider).rules();

  /// Crea [rule] (sin id) o guarda sus cambios. Si falla, `ApiFailure`.
  Future<AdminRewardRule> save(AdminRewardRule rule) async {
    final repository = ref.read(adminRewardsRepositoryProvider);
    final saved = rule.id == null
        ? await repository.createRule(rule)
        : await repository.updateRule(rule);
    final current = state.value ?? const [];
    state = AsyncData([
      if (rule.id == null) saved,
      for (final existing in current)
        existing.id == saved.id ? saved : existing,
    ]);
    return saved;
  }

  /// Borra la regla [id] (solo si nunca dio puntos).
  Future<void> delete(String id) async {
    await ref.read(adminRewardsRepositoryProvider).deleteRule(id);
    state = AsyncData([
      for (final rule in state.value ?? const <AdminRewardRule>[])
        if (rule.id != id) rule,
    ]);
  }
}

/// Los clientes con su saldo, filtrados por lo buscado ('' para todos).
final adminRewardCustomersProvider = AsyncNotifierProvider.autoDispose
    .family<
      AdminRewardCustomersNotifier,
      PageList<AdminRewardCustomer>,
      String
    >(AdminRewardCustomersNotifier.new);

class AdminRewardCustomersNotifier extends PagedNotifier<AdminRewardCustomer> {
  AdminRewardCustomersNotifier(this.search);

  final String search;

  @override
  Future<PageList<AdminRewardCustomer>> fetch(int page) => ref
      .read(adminRewardsRepositoryProvider)
      .customers(search: search, page: page);
}

/// Un cliente con su historial.
final adminRewardCustomerProvider = FutureProvider.autoDispose
    .family<AdminRewardCustomerDetail, String>(
      (ref, userId) =>
          ref.read(adminRewardsRepositoryProvider).customer(userId),
    );

/// Lo del mes de la tienda.
final adminRewardSummaryProvider =
    FutureProvider.autoDispose<AdminRewardSummary>(
      (ref) => ref.read(adminRewardsRepositoryProvider).summary(),
    );
