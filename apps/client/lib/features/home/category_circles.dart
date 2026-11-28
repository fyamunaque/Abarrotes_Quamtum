import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/catalog_providers.dart';
import '../../catalog/category.dart';
import '../../router/routes.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../catalog/category_photo.dart';
import '../shared/account.dart';

/// "Compra por categorías", con "Ver todas ›" (el catálogo): un círculo por
/// categoría con su foto (sin foto, su color con la inicial; los colores van
/// en orden, así dos vecinas no se repiten) y el nombre debajo, en dos
/// líneas como máximo. Tocar uno abre el catálogo de esa categoría.
///
/// En escritorio, círculos de 88 px en una fila con flechas si no entran; en
/// el teléfono, de 64 px en una fila que se desliza. Mientras cargan o si
/// fallan, no ocupan lugar.
class CategoryCircles extends ConsumerStatefulWidget {
  const CategoryCircles({super.key});

  @override
  ConsumerState<CategoryCircles> createState() => _CategoryCirclesState();
}

class _CategoryCirclesState extends ConsumerState<CategoryCircles> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Las flechas aparecen y se van según dónde está la fila.
    _scroll.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    final target = (_scroll.offset + delta).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (NeilsMotion.reduced(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: NeilsMotion.page,
        curve: NeilsMotion.ease,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value;
    if (categories == null || categories.isEmpty) {
      return const SizedBox.shrink();
    }
    final wide = MediaQuery.sizeOf(context).width >= AccountActions.wideFrom;
    final pairs = context.palette.placeholderPairs;
    final row = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // En el teléfono, hasta el borde de la pantalla: se ve que sigue.
      clipBehavior: wide ? Clip.hardEdge : Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, category) in categories.indexed)
            _Circle(
              key: ValueKey('category-${category.id}'),
              category: category,
              colors: pairs[i % pairs.length],
              diameter: wide ? 88 : 64,
              onTap: () => context.go(Routes.catalogOf(category.id)),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Compra por categorías',
                    style: wide
                        ? Theme.of(context).textTheme.titleLarge
                        : Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go(Routes.catalog),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Ver todas'),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!wide)
            row
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final step = constraints.maxWidth * 0.8;
                // Sin medir todavía, sin flechas: al medir (y al cambiar de
                // ancho) avisa ScrollMetricsNotification.
                final position =
                    _scroll.hasClients && _scroll.position.hasContentDimensions
                    ? _scroll.position
                    : null;
                final back = position != null && position.pixels > 1;
                final more =
                    position != null &&
                    position.pixels < position.maxScrollExtent - 1;
                return Stack(
                  children: [
                    NotificationListener<ScrollMetricsNotification>(
                      onNotification: (_) {
                        setState(() {});
                        return false;
                      },
                      child: row,
                    ),
                    if (back)
                      PositionedDirectional(
                        start: 0,
                        top: 22,
                        child: _Arrow(
                          next: false,
                          onPressed: () => _scrollBy(-step),
                        ),
                      ),
                    if (more)
                      PositionedDirectional(
                        end: 0,
                        top: 22,
                        child: _Arrow(
                          next: true,
                          onPressed: () => _scrollBy(step),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Una categoría: el círculo y el nombre debajo.
class _Circle extends StatelessWidget {
  const _Circle({
    super.key,
    required this.category,
    required this.colors,
    required this.diameter,
    required this.onTap,
  });

  final Category category;
  final (Color, Color) colors;
  final double diameter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: diameter + 32,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            children: [
              ClipOval(
                child: SizedBox.square(
                  dimension: diameter,
                  child: CategoryPhoto(
                    category: category,
                    colors: colors,
                    showInitial: true,
                    initialStyle: diameter >= 80
                        ? text.headlineMedium
                        : text.titleLarge,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: text.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La flecha de un costado de la fila de círculos.
class _Arrow extends StatelessWidget {
  const _Arrow({required this.next, required this.onPressed});

  final bool next;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IconButton(
      tooltip: next ? 'Más categorías' : 'Categorías anteriores',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.ink,
        elevation: 2,
        shadowColor: palette.scrim,
        side: BorderSide(color: palette.line),
        fixedSize: const Size.square(44),
      ),
      icon: Icon(next ? Icons.chevron_right : Icons.chevron_left, size: 28),
    );
  }
}
