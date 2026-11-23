import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/banners/admin_banner_providers.dart';
import '../../../banners/store_banner.dart';
import '../../../common/days.dart';
import '../../../router/routes.dart';
import '../../../theme/palette.dart';
import '../../shared/date_format.dart';
import '../../shared/error_message.dart';
import '../shared/admin_page.dart';
import '../shared/panel_tabs.dart';
import 'banner_form.dart';
import 'banner_thumbnail.dart';
import 'promotions_tabs.dart';
import 'store_link_label.dart';

/// Promociones › Banners (con `promotions.manage`): los banners de la
/// portada, el carrusel y el intermedio, cada uno con su miniatura, a dónde
/// lleva, sus días y su estado; subir, bajar, editar y borrar.
class AdminBannersScreen extends ConsumerWidget {
  const AdminBannersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(adminBannersProvider);
    return AdminPage(
      title: 'Promociones',
      actions: [
        FilledButton.icon(
          onPressed: () => openBannerForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo banner'),
        ),
      ],
      children: [
        const PanelTabs(tabs: promotionsTabs, current: Routes.adminBanners),
        const SizedBox(height: 16),
        switch (banners) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final placement in BannerPlacement.values)
                _PlacementGroup(
                  placement,
                  [
                    for (final banner in value)
                      if (banner.placement == placement) banner,
                  ]..sort((a, b) => a.position - b.position),
                ),
            ],
          ),
          AsyncError(:final error) => Column(
            children: [
              Text(errorMessage(error, 'No se pudieron cargar los banners.')),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(adminBannersProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
          _ => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}

/// Abre el formulario (de [banner] o de uno nuevo) y, al guardar, lo avisa.
Future<void> openBannerForm(BuildContext context, {StoreBanner? banner}) async {
  final message = await showBannerForm(context, banner: banner);
  if (message == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// El título del lugar ("Carrusel", "Intermedio") y sus banners en orden.
class _PlacementGroup extends ConsumerWidget {
  const _PlacementGroup(this.placement, this.banners);

  final BannerPlacement placement;
  final List<StoreBanner> banners;

  static String titleOf(BannerPlacement placement) => switch (placement) {
    BannerPlacement.carousel => 'Carrusel',
    BannerPlacement.middle => 'Intermedio',
  };

  /// Cambia de lugar el banner [index] con su vecino ([by] = -1 sube, 1
  /// baja).
  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    int index,
    int by,
  ) async {
    final ids = [for (final banner in banners) banner.id];
    final moved = ids.removeAt(index);
    ids.insert(index + by, moved);
    await _run(
      context,
      () => ref.read(adminBannersProvider.notifier).reorder(placement, ids),
      'No se pudo cambiar el orden.',
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    StoreBanner banner,
  ) async {
    final confirmed = await confirmAction(
      context,
      title: '¿Borrar ${banner.name}?',
      message: 'Se borran sus imágenes. No se puede deshacer.',
      confirmLabel: 'Borrar',
    );
    if (!confirmed || !context.mounted) return;
    await _run(
      context,
      () => ref.read(adminBannersProvider.notifier).delete(banner.id),
      'No se pudo borrar el banner.',
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String fallback,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessage(error, fallback))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(titleOf(placement), style: text.titleMedium),
          ),
          const SizedBox(height: 8),
          if (banners.isEmpty)
            Text(
              'Todavía no hay banners aquí.',
              style: text.bodyMedium?.copyWith(color: context.palette.inkMuted),
            )
          else
            for (final (i, banner) in banners.indexed)
              _BannerRow(
                banner,
                onUp: i == 0 ? null : () => _move(context, ref, i, -1),
                onDown: i == banners.length - 1
                    ? null
                    : () => _move(context, ref, i, 1),
                onDelete: () => _delete(context, ref, banner),
              ),
        ],
      ),
    );
  }
}

/// Un banner: su miniatura, su nombre, a dónde lleva, sus días, su estado y
/// sus acciones. En pantallas angostas, la miniatura va arriba.
class _BannerRow extends StatelessWidget {
  const _BannerRow(
    this.banner, {
    required this.onUp,
    required this.onDown,
    required this.onDelete,
  });

  final StoreBanner banner;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback onDelete;

  static String statusLabel(BannerStatus status) => switch (status) {
    BannerStatus.active => 'Activo',
    BannerStatus.scheduled => 'Programado',
    BannerStatus.expired => 'Terminado',
    BannerStatus.disabled => 'Apagado',
  };

  String _days(BuildContext context) => switch ((
    banner.startDay,
    banner.endDay,
  )) {
    (final start?, final end?) => formatStoreRange(
      context,
      parseDay(start),
      parseDay(end),
    ),
    (final start?, null) =>
      'Desde el ${formatStoreDay(context, parseDay(start))}',
    (null, final end?) => 'Hasta el ${formatStoreDay(context, parseDay(end))}',
    (null, null) => 'Sin fechas',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final muted = theme.textTheme.bodySmall?.copyWith(color: palette.inkMuted);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(banner.name, style: theme.textTheme.titleSmall),
        const SizedBox(height: 2),
        StoreLinkLabel(banner.target, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(_days(context), style: muted),
            _StatusTag(statusLabel(banner.status), banner.status),
          ],
        ),
        if (banner.targetMissing) ...[
          const SizedBox(height: 4),
          Text(
            'Su destino ya no existe',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
    final actions = Wrap(
      children: [
        IconButton(
          tooltip: 'Subir ${banner.name}',
          icon: const Icon(Icons.arrow_upward),
          onPressed: onUp,
        ),
        IconButton(
          tooltip: 'Bajar ${banner.name}',
          icon: const Icon(Icons.arrow_downward),
          onPressed: onDown,
        ),
        IconButton(
          tooltip: 'Editar ${banner.name}',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => openBannerForm(context, banner: banner),
        ),
        IconButton(
          tooltip: 'Borrar ${banner.name}',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ],
    );
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BannerThumbnail(banner),
                  const SizedBox(height: 10),
                  info,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: actions,
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 200, child: BannerThumbnail(banner)),
                const SizedBox(width: 16),
                Expanded(child: info),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// El estado, en su color: activo en verde, programado en ámbar y los
/// demás apagados.
class _StatusTag extends StatelessWidget {
  const _StatusTag(this.label, this.status);

  final String label;
  final BannerStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (status) {
      BannerStatus.active => palette.positive,
      BannerStatus.scheduled => palette.caution,
      BannerStatus.expired || BannerStatus.disabled => palette.inkMuted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}
