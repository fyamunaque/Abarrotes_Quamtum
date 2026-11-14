import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/rewards.dart';
import '../../rewards/rewards_providers.dart';
import '../../theme/palette.dart';
import '../catalog/product_photo.dart';
import '../shared/error_message.dart';
import 'points_format.dart';

/// El catálogo de premios de Mis recompensas: filas en el teléfono y
/// tarjetas (de a dos) desde [cardsFrom] de ancho. Cada premio con su foto,
/// su nombre y su costo; abajo, "Canjear" si alcanza o cuánto falta, y
/// "Agotado" o "Solo VIP" cuando corresponde.
class RewardCatalog extends ConsumerWidget {
  const RewardCatalog({super.key, required this.pointsName});

  final String pointsName;

  /// Desde este ancho (del catálogo), tarjetas de a dos.
  static const cardsFrom = 520.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.palette.inkMuted);
    return switch (ref.watch(rewardCatalogProvider)) {
      AsyncData(:final value) when value.isEmpty => Text(
        'Por ahora no hay premios para canjear.',
        style: muted,
      ),
      AsyncData(:final value) => LayoutBuilder(
        builder: (context, constraints) {
          final tiles = [
            for (final item in value)
              _RewardItemTile(item, pointsName: pointsName),
          ];
          if (constraints.maxWidth < cardsFrom) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, tile) in tiles.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  tile,
                ],
              ],
            );
          }
          const gap = 12.0;
          final width = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final tile in tiles) SizedBox(width: width, child: tile),
            ],
          );
        },
      ),
      AsyncError(:final error) => Text(
        errorMessage(error, 'No se pudieron cargar los premios.'),
        style: muted,
      ),
      _ => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
    };
  }
}

/// Un premio: la foto a la izquierda, el nombre, el costo, sus etiquetas y,
/// abajo, "Canjear" o cuánto falta.
class _RewardItemTile extends ConsumerStatefulWidget {
  const _RewardItemTile(this.item, {required this.pointsName});

  final RewardCatalogItem item;
  final String pointsName;

  @override
  ConsumerState<_RewardItemTile> createState() => _RewardItemTileState();
}

class _RewardItemTileState extends ConsumerState<_RewardItemTile> {
  bool _busy = false;

  Future<void> _redeem() async {
    final item = widget.item;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Canjear ${item.name} por ${formatPoints(item.pointsCost)} '
          '${widget.pointsName}',
        ),
        content: const Text('Te dejamos un vale en Mis vales.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Canjear'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(rewardsMeProvider.notifier).redeem(item.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Listo: tu vale está en Mis vales.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorMessage(error, 'No se pudo canjear el premio.')),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 64,
                    child: ProductPhoto(
                      item.imageUrl,
                      name: item.name,
                      colorKey: item.id,
                      initialSize: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: text.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        '${formatPoints(item.pointsCost)} '
                        '${widget.pointsName}',
                        style: text.bodyMedium?.copyWith(
                          color: palette.brandText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (item.description case final description?) ...[
                        const SizedBox(height: 2),
                        Text(description, style: muted),
                      ],
                      if (item.soldOut || item.vipOnly) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (item.soldOut) const _Tag('Agotado'),
                            if (item.vipOnly) const _Tag('Solo VIP'),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (item.available)
              FilledButton(
                onPressed: _busy ? null : _redeem,
                child: const Text('Canjear'),
              )
            else if (!item.soldOut && item.missingPoints > 0)
              Text(
                'Te faltan ${formatPoints(item.missingPoints)} '
                '${widget.pointsName}',
                style: muted,
              ),
          ],
        ),
      ),
    );
  }
}

/// "Agotado" o "Solo VIP".
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: palette.inkMuted, fontWeight: FontWeight.w700),
      ),
    );
  }
}
