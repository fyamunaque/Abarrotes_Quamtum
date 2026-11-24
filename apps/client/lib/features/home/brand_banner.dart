import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../router/routes.dart';
import '../../store/store_providers.dart';
import '../../theme/brand_images.dart';
import '../../theme/palette.dart';
import '../shared/brand.dart';
import '../shared/diagonal_band.dart';

/// El banner de la marca, en el marco de los banners (4:1; en el teléfono,
/// [compact], 4:3): lo que sale arriba de la portada mientras no hay banners.
/// El titular (con "y cafeterías" en rojo), el horario de la tienda y "Ver
/// catálogo" sobre el tinte de la marca, y la franja diagonal con el logo (o
/// la foto de la portada): a la derecha en escritorio, arriba en el teléfono.
///
/// El texto se arma a un ancho fijo y se achica si el marco no alcanza, como
/// una imagen: nunca se desborda.
class BrandBanner extends ConsumerWidget {
  const BrandBanner({super.key, this.compact = false});

  final bool compact;

  /// El ancho del contenido de la portada: el texto se alinea con él.
  static const _contentWidth = 1120.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hours = ref.watch(storeSettingsProvider).value?.openingHours?.trim();
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final copy = SizedBox(
      width: compact ? 320 : 540,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Un solo encabezado para el lector de pantalla.
          MergeSemantics(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Insumos para restaurantes '),
                    TextSpan(
                      text: 'y cafeterías',
                      style: TextStyle(color: palette.brandText),
                    ),
                  ],
                ),
                style: (compact ? text.headlineSmall : text.displaySmall)
                    ?.copyWith(height: 1.1),
              ),
            ),
          ),
          if (hours != null && hours.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Atendemos $hours',
              style: text.labelLarge?.copyWith(color: palette.ink),
            ),
          ],
          SizedBox(height: compact ? 14 : 20),
          FilledButton.icon(
            onPressed: () => context.go(Routes.catalog),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Ver catálogo'),
          ),
        ],
      ),
    );
    Widget fitted(EdgeInsetsGeometry padding) => Padding(
      padding: padding,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: copy,
        ),
      ),
    );

    return AspectRatio(
      aspectRatio: compact ? 4 / 3 : 4,
      child: ColoredBox(
        color: palette.brandTint,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final band = DiagonalBand(
              image: BrandImages.hero,
              child: Opacity(
                opacity: 0.7,
                child: NeilsLogo.white(height: constraints.maxHeight * 0.4),
              ),
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 36, child: band),
                  Expanded(
                    flex: 64,
                    child: fitted(const EdgeInsets.fromLTRB(16, 12, 16, 16)),
                  ),
                ],
              );
            }
            final start = math.max(
              24.0,
              (constraints.maxWidth - _contentWidth) / 2,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 58,
                  child: fitted(
                    EdgeInsetsDirectional.fromSTEB(start, 20, 24, 20),
                  ),
                ),
                Expanded(flex: 42, child: band),
              ],
            );
          },
        ),
      ),
    );
  }
}
