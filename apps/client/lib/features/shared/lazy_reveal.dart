import 'package:flutter/widgets.dart';

/// Lo de más abajo de una pantalla larga, construido recién cuando hace
/// falta: hasta que su borde de arriba queda a [margin] px o menos de la
/// parte de abajo de la pantalla, ocupa [placeholderHeight] vacío. Desde ahí
/// construye [builder] y no vuelve atrás. Escucha el [Scrollable] más
/// cercano (en la portada, para pedir los estantes de categoría al bajar).
class LazyReveal extends StatefulWidget {
  const LazyReveal({
    super.key,
    required this.builder,
    this.margin = 600,
    this.placeholderHeight = 320,
  });

  final WidgetBuilder builder;
  final double margin;
  final double placeholderHeight;

  @override
  State<LazyReveal> createState() => _LazyRevealState();
}

class _LazyRevealState extends State<LazyReveal> {
  bool _shown = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  /// Si ya está cerca, se construye.
  void _check() {
    if (_shown || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height + widget.margin) return;
    _position?.removeListener(_check);
    _position = null;
    setState(() => _shown = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_shown) return widget.builder(context);
    // Después de cada armado (al abrir, al cambiar el tamaño), mira si ya
    // está cerca; al desplazarse, lo avisa la posición.
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    return SizedBox(height: widget.placeholderHeight);
  }
}
