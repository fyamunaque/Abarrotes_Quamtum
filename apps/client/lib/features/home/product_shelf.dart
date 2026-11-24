import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/product.dart';
import '../../router/navigation.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../catalog/product_card.dart';
import '../shared/account.dart';

/// Un estante de la portada: la barra roja con [title] y "Ver todo" (lleva a
/// [seeAllRoute]), y debajo hasta [maxProducts] tarjetas de producto en una
/// fila que se desliza.
///
/// En escritorio caben las que entran a unos 200 px (5 en el ancho de la
/// portada), con flechas ("Anteriores" / "Siguientes") que pasan de página y
/// puntitos de página. En el teléfono, tarjetas de [minCardWidth] que se
/// deslizan con el dedo, con la siguiente asomando. Mientras carga, 4
/// tarjetas grises; vacío o con error, no ocupa lugar.
class ProductShelf extends StatefulWidget {
  const ProductShelf({
    super.key,
    required this.title,
    required this.products,
    required this.seeAllRoute,
    this.seeAllLabel = 'Ver todo',
    this.withoutHero = const {},
  });

  static const maxProducts = 12;

  /// Ninguna tarjeta es más angosta.
  static const minCardWidth = 168.0;

  final String title;
  final AsyncValue<List<Product>> products;
  final String seeAllRoute;
  final String seeAllLabel;

  /// Los productos que ya se ven más arriba en la pantalla: su foto no es el
  /// [Hero] del detalle (dos con la misma etiqueta rompen la transición).
  final Set<String> withoutHero;

  @override
  State<ProductShelf> createState() => _ProductShelfState();
}

class _ProductShelfState extends State<ProductShelf> {
  /// En escritorio, el ancho al que apunta cada tarjeta.
  static const _targetWidth = 200.0;
  static const _wideGap = 16.0;
  static const _phoneGap = 12.0;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Las flechas y los puntitos siguen a la fila.
    _scroll.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = switch (widget.products) {
      AsyncValue(value: final list?) => list,
      AsyncValue(hasError: true) => const <Product>[],
      _ => null,
    };
    if (products != null && products.isEmpty) return const SizedBox.shrink();
    final wide = MediaQuery.sizeOf(context).width >= AccountActions.wideFrom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          title: widget.title,
          seeAllLabel: widget.seeAllLabel,
          onSeeAll: () => context.go(widget.seeAllRoute),
          compact: !wide,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final layout = _Layout.of(constraints.maxWidth, wide: wide);
            if (products == null) return _Loading(layout);
            return _row(
              products.take(ProductShelf.maxProducts).toList(),
              layout,
              wide: wide,
            );
          },
        ),
      ],
    );
  }

  Widget _row(List<Product> products, _Layout layout, {required bool wide}) {
    final row = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // En el teléfono, la fila se dibuja hasta el borde de la pantalla (por
      // fuera del margen): se ve cortada la tarjeta que sigue.
      clipBehavior: wide ? Clip.hardEdge : Clip.none,
      // Lugar para que la tarjeta suba 2 px con el mouse encima.
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, product) in products.indexed) ...[
            if (i > 0) SizedBox(width: layout.gap),
            SizedBox(
              width: layout.cardWidth,
              child: ProductCard(
                key: ValueKey(product.id),
                product: product,
                hero: !widget.withoutHero.contains(product.id),
                onTap: () => context.openProduct(product.id, product: product),
              ),
            ),
          ],
        ],
      ),
    );
    final pages = (products.length / layout.perPage).ceil();
    if (!wide || pages < 2) return row;

    final page = _currentPage(pages, layout);
    // Las flechas, a la altura del centro de la foto.
    final arrowTop = 4 + layout.cardWidth * 3 / 4 / 2 - 22;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            row,
            if (page > 0)
              PositionedDirectional(
                start: -12,
                top: arrowTop,
                child: _Arrow(
                  next: false,
                  onPressed: () => _goTo(page - 1, layout),
                ),
              ),
            if (page < pages - 1)
              PositionedDirectional(
                end: -12,
                top: arrowTop,
                child: _Arrow(
                  next: true,
                  onPressed: () => _goTo(page + 1, layout),
                ),
              ),
          ],
        ),
        _PageDots(count: pages, current: page),
      ],
    );
  }

  /// Dónde empieza la página [page]; la última, al final de la fila.
  double _offsetOf(int page, _Layout layout) {
    final offset = page * layout.perPage * (layout.cardWidth + layout.gap);
    if (!_scroll.hasClients) return offset;
    return math.min(offset, _scroll.position.maxScrollExtent);
  }

  int _currentPage(int pages, _Layout layout) {
    if (!_scroll.hasClients) return 0;
    final offset = _scroll.offset;
    var nearest = 0;
    for (var page = 1; page < pages; page++) {
      if ((_offsetOf(page, layout) - offset).abs() <
          (_offsetOf(nearest, layout) - offset).abs()) {
        nearest = page;
      }
    }
    return nearest;
  }

  void _goTo(int page, _Layout layout) {
    final offset = _offsetOf(page, layout);
    if (NeilsMotion.reduced(context)) {
      _scroll.jumpTo(offset);
    } else {
      _scroll.animateTo(
        offset,
        duration: NeilsMotion.page,
        curve: NeilsMotion.ease,
      );
    }
  }
}

/// Cuántas tarjetas por página, de qué ancho y con cuánto espacio.
class _Layout {
  const _Layout(this.cardWidth, this.gap, this.perPage);

  factory _Layout.of(double width, {required bool wide}) {
    if (!wide) {
      return const _Layout(
        ProductShelf.minCardWidth,
        _ProductShelfState._phoneGap,
        1,
      );
    }
    const gap = _ProductShelfState._wideGap;
    var perPage = math.max(
      1,
      ((width + gap) / (_ProductShelfState._targetWidth + gap)).floor(),
    );
    double widthOf(int n) => (width - gap * (n - 1)) / n;
    while (perPage > 1 && widthOf(perPage) < ProductShelf.minCardWidth) {
      perPage--;
    }
    return _Layout(
      math.max(widthOf(perPage), ProductShelf.minCardWidth),
      gap,
      perPage,
    );
  }

  final double cardWidth;
  final double gap;
  final int perPage;
}

/// La barra del estante: el título en blanco sobre el rojo de la marca y
/// "Ver todo ›".
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.seeAllLabel,
    required this.onSeeAll,
    required this.compact,
  });

  final String title;
  final String seeAllLabel;
  final VoidCallback onSeeAll;

  /// En el teléfono, el título más chico: entra en una línea.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Material(
      color: palette.brandFill,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (compact ? text.titleSmall : text.titleMedium)
                      ?.copyWith(
                        color: palette.onBrand,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(foregroundColor: palette.onBrand),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(seeAllLabel),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Las 4 tarjetas grises mientras carga.
class _Loading extends StatelessWidget {
  const _Loading(this.layout);

  final _Layout layout;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) SizedBox(width: layout.gap),
              SizedBox(
                key: ValueKey('shelf-loading-$i'),
                width: layout.cardWidth,
                height: layout.cardWidth * 3 / 4 + 160,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// La flecha de un costado de la fila.
class _Arrow extends StatelessWidget {
  const _Arrow({required this.next, required this.onPressed});

  final bool next;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IconButton(
      tooltip: next ? 'Siguientes' : 'Anteriores',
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

/// Los puntitos de página, abajo de la fila.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = NeilsMotion.reduced(context)
        ? Duration.zero
        : NeilsMotion.hover;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                key: ValueKey('shelf-dot-$i'),
                duration: duration,
                curve: NeilsMotion.ease,
                width: i == current ? 20 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == current ? palette.brandFill : palette.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
