import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/rewards.dart';
import '../../rewards/rewards_providers.dart';
import '../../theme/palette.dart';
import '../catalog/product_tile.dart';
import '../shared/date_format.dart';
import '../shared/error_message.dart';
import 'points_format.dart';

/// El historial de puntos de la cuenta, el más nuevo primero, en filas, con
/// "Ver más" mientras haya.
class RewardEntriesList extends ConsumerWidget {
  const RewardEntriesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(rewardEntriesProvider);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.palette.inkMuted);
    return switch (entries) {
      AsyncData(:final value) when value.items.isEmpty => Text(
        'Todavía no tienes movimientos. Tus pedidos entregados suman puntos.',
        style: muted,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductRows(
            children: [for (final entry in value.items) RewardEntryRow(entry)],
          ),
          if (value.hasMore) ...[
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton(
                onPressed: value.loadingMore
                    ? null
                    : () => _loadMore(context, ref),
                child: const Text('Ver más'),
              ),
            ),
          ],
        ],
      ),
      AsyncError(:final error) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            errorMessage(error, 'No se pudo cargar tu historial de puntos.'),
            style: muted,
          ),
          TextButton(
            onPressed: () => ref.invalidate(rewardEntriesProvider),
            child: const Text('Reintentar'),
          ),
        ],
      ),
      _ => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
    };
  }

  Future<void> _loadMore(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(rewardEntriesProvider.notifier).loadMore();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                errorMessage(error, 'No se pudieron cargar más movimientos.'),
              ),
            ),
          );
      }
    }
  }
}

/// Un movimiento: de dónde vino (el pedido, el motivo o qué pasó), la
/// fecha y los puntos con su signo (los que suman, en verde).
class RewardEntryRow extends StatelessWidget {
  const RewardEntryRow(this.entry, {super.key});

  final RewardEntry entry;

  /// Qué fue el movimiento, en palabras del cliente.
  static String titleOf(RewardEntry entry) => switch (entry.kind) {
    RewardEntryKind.earned when entry.orderNumber != null =>
      'Pedido N.º ${entry.orderNumber}',
    RewardEntryKind.earned => entry.reason ?? 'Puntos ganados',
    RewardEntryKind.redeemed => entry.reason ?? 'Canje',
    RewardEntryKind.expired => 'Vencieron por inactividad',
    RewardEntryKind.adjusted => entry.reason ?? 'Ajuste de la tienda',
    RewardEntryKind.refunded => entry.reason ?? 'Devolución',
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titleOf(entry), style: text.bodyLarge),
                Text(
                  formatDate(context, entry.createdAt),
                  style: text.bodySmall?.copyWith(color: palette.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            signedPoints(entry.points),
            style: text.titleMedium?.copyWith(
              color: entry.points > 0 ? palette.positive : palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
