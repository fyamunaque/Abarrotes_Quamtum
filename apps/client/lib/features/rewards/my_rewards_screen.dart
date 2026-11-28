import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/rewards_providers.dart';
import '../../theme/palette.dart';
import '../shared/brand.dart';
import '../shared/error_message.dart';
import 'my_vouchers.dart';
import 'referral_card.dart';
import 'reward_catalog.dart';
import 'reward_entries_list.dart';
import 'rewards_balance_card.dart';

/// "Mis recompensas" (`/recompensas`, con cuenta): el saldo y cuándo vence,
/// los premios para canjear, "Mis vales", el historial y el código para
/// invitar (y el de quien invitó, mientras se pueda). Con las recompensas
/// apagadas, lo dice.
class MyRewardsScreen extends ConsumerWidget {
  const MyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.palette.inkMuted);
    final me = ref.watch(rewardsMeProvider);
    return PublicScaffold(
      title: 'Mis recompensas',
      maxWidth: 640,
      showCartBar: false,
      onRefresh: () async {
        ref
          ..invalidate(rewardsMeProvider)
          ..invalidate(rewardCatalogProvider)
          ..invalidate(myVouchersProvider)
          ..invalidate(rewardEntriesProvider);
        await ref.read(rewardsMeProvider.future);
      },
      child: switch (me) {
        AsyncData(:final value?) when value.enabled => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Mis recompensas', style: text.headlineMedium),
            const SizedBox(height: 16),
            RewardsBalanceCard(value),
            const SizedBox(height: 32),
            Text('Premios', style: text.titleLarge),
            const SizedBox(height: 12),
            RewardCatalog(pointsName: value.pointsName),
            const SizedBox(height: 32),
            Text('Mis vales', style: text.titleLarge),
            const SizedBox(height: 12),
            const MyVouchers(),
            const SizedBox(height: 32),
            Text('Tu historial', style: text.titleLarge),
            const SizedBox(height: 12),
            const RewardEntriesList(),
            const SizedBox(height: 32),
            ReferralCard(value),
          ],
        ),
        AsyncData() => Text(
          'Las recompensas no están disponibles por ahora.',
          style: muted,
        ),
        AsyncError(:final error) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              errorMessage(error, 'No se pudieron cargar tus recompensas.'),
              style: muted,
            ),
            TextButton(
              onPressed: () => ref.invalidate(rewardsMeProvider),
              child: const Text('Reintentar'),
            ),
          ],
        ),
        _ => const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        ),
      },
    );
  }
}
