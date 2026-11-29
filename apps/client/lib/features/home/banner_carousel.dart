import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../banners/store_banner.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../catalog/product_photo.dart';

/// El carrusel de arriba de la portada: los banners de carrusel, en su orden,
/// cada uno un botón (con su nombre para el lector de pantalla) que lleva a su
/// destino.
///
/// El marco: 4:1 en escritorio; en el teléfono ([compact]) 4:3 si algún
/// banner trae imagen de teléfono (el que no, muestra la de escritorio
/// completa, con el fondo arriba y abajo) y 4:1 si ninguno. Las imágenes van
/// completas; una que no carga deja el marco con su color.
///
/// Avanza solo cada [interval], y vuelve al primero después del último. Se
/// detiene con el puntero encima o mientras el dedo lo toca, y no avanza
/// solo con "reducir animaciones" ni mientras no se ve. En escritorio, las
/// flechas a los costados; en el teléfono, se desliza. Los puntitos, abajo.
/// Con un banner, sin flechas, puntitos ni avance; sin banners, [fallback].
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({
    super.key,
    required this.banners,
    required this.fallback,
    this.compact = false,
  });

  static const interval = Duration(seconds: 6);

  final List<StoreBanner> banners;
  final Widget fallback;
  final bool compact;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  /// Vueltas hacia atrás disponibles: así "siguiente" después del último y
  /// "anterior" desde el primero se mueven sin saltar.
  static const _loops = 1000;

  late PageController _pages = PageController(initialPage: _start);
  late int _page = _start;
  Timer? _timer;
  bool _hovered = false;
  bool _touched = false;
  bool _visible = true;

  int get _count => widget.banners.length;
  int get _start => _count > 1 ? _count * _loops : 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _schedule();
  }

  @override
  void didUpdateWidget(BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != _count) {
      _pages.dispose();
      _pages = PageController(initialPage: _start);
      _page = _start;
    }
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// Vuelve a contar [BannerCarousel.interval] para pasar al siguiente, si
  /// corresponde avanzar solo.
  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (_count < 2 ||
        _hovered ||
        _touched ||
        !_visible ||
        NeilsMotion.reduced(context)) {
      return;
    }
    _timer = Timer(BannerCarousel.interval, () => _go(_page + 1));
  }

  void _go(int page) {
    if (!mounted || !_pages.hasClients) return;
    if (NeilsMotion.reduced(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: NeilsMotion.page,
        curve: NeilsMotion.ease,
      );
    }
  }

  void _setHovered(bool value) {
    _hovered = value;
    _schedule();
  }

  void _setTouched(bool value) {
    _touched = value;
    _schedule();
  }

  /// La proporción del marco.
  double get _aspect {
    if (!widget.compact) return 4;
    final phone = widget.banners.any((b) => b.phoneImageUrl != null);
    return phone ? 4 / 3 : 4;
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return widget.fallback;
    final several = _count > 1;
    final frame = AspectRatio(
      aspectRatio: _aspect,
      child: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: (_) => _setTouched(true),
              onPointerUp: (_) => _setTouched(false),
              onPointerCancel: (_) => _setTouched(false),
              child: PageView.builder(
                controller: _pages,
                itemCount: several ? null : 1,
                physics: several ? null : const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() => _page = page);
                  _schedule();
                },
                itemBuilder: (context, page) => _BannerPage(
                  banner: widget.banners[page % _count],
                  compact: widget.compact,
                ),
              ),
            ),
          ),
          if (several && !widget.compact) ...[
            _Arrow(next: false, onPressed: () => _go(_page - 1)),
            _Arrow(next: true, onPressed: () => _go(_page + 1)),
          ],
        ],
      ),
    );
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          frame,
          if (several) _Dots(count: _count, current: _page % _count),
        ],
      ),
    );
  }
}

/// Un banner: su imagen completa sobre el color del marco, y el botón que
/// lleva a su destino.
class _BannerPage extends StatelessWidget {
  const _BannerPage({required this.banner, required this.compact});

  final StoreBanner banner;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final variant = compact && banner.phoneImageUrl != null
        ? BannerVariant.phone
        : BannerVariant.desktop;
    final url = ProductPhoto.resolve(banner.imageOf(variant));
    return Semantics(
      button: true,
      label: banner.name,
      child: ColoredBox(
        color: context.palette.surfaceAlt,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url != null)
              Image.network(
                url.toString(),
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                // En la web, una URL de otro sitio que no permite descargarla
                // (CORS) se muestra en un <img>, que no se lleva los toques.
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                // Si no carga, queda el marco con su color.
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: () => context.go(banner.target.route)),
            ),
          ],
        ),
      ),
    );
  }
}

/// La flecha de un costado, sobre la imagen.
class _Arrow extends StatelessWidget {
  const _Arrow({required this.next, required this.onPressed});

  final bool next;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PositionedDirectional(
      start: next ? null : 16,
      end: next ? 16 : null,
      top: 0,
      bottom: 0,
      child: Center(
        child: IconButton(
          tooltip: next ? 'Banner siguiente' : 'Banner anterior',
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: palette.surface.withValues(alpha: 0.92),
            foregroundColor: palette.ink,
            elevation: 2,
            shadowColor: palette.scrim,
            fixedSize: const Size.square(44),
          ),
          icon: Icon(next ? Icons.chevron_right : Icons.chevron_left, size: 28),
        ),
      ),
    );
  }
}

/// Los puntitos de abajo: el del banner que se ve, más largo y en rojo.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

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
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                key: ValueKey('banner-dot-$i'),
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
