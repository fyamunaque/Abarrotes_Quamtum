import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Una pestaña de una sección del panel: su nombre, su ícono y su ruta.
typedef PanelTab = ({String label, IconData icon, String path});

/// Las pestañas de una sección (p. ej. Pedidos: todos y para recoger). Cada
/// una es una ruta; [current] es la de la pantalla abierta. En un teléfono
/// van sin ícono. Cada nombre va en una línea: si no entran todas (p. ej.
/// las seis de Recompensas en un teléfono), se deslizan de costado y la
/// abierta queda a la vista.
class PanelTabs extends StatefulWidget {
  const PanelTabs({super.key, required this.tabs, required this.current});

  final List<PanelTab> tabs;
  final String current;

  /// Desde este ancho, cada pestaña lleva su ícono.
  static const iconsMinWidth = 440.0;

  @override
  State<PanelTabs> createState() => _PanelTabsState();
}

class _PanelTabsState extends State<PanelTabs> {
  final _open = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOpen());
  }

  @override
  void didUpdateWidget(PanelTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showOpen());
    }
  }

  /// Lleva la pestaña abierta a la vista, si las pestañas se deslizan.
  void _showOpen() {
    final context = _open.currentContext;
    if (!mounted || context == null) return;
    Scrollable.ensureVisible(context, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final icons = constraints.maxWidth >= PanelTabs.iconsMinWidth;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<String>(
              segments: [
                for (final tab in widget.tabs)
                  ButtonSegment(
                    value: tab.path,
                    label: Text(
                      tab.label,
                      key: tab.path == widget.current ? _open : null,
                      maxLines: 1,
                      softWrap: false,
                    ),
                    icon: icons ? Icon(tab.icon) : null,
                  ),
              ],
              selected: {widget.current},
              showSelectedIcon: false,
              onSelectionChanged: (selected) => context.go(selected.single),
            ),
          ),
        );
      },
    );
  }
}
