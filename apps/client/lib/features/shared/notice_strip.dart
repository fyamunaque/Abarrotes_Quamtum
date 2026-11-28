import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../store/store_providers.dart';
import '../../theme/palette.dart';

/// El aviso de arriba de la tienda ("Usa el código VERANO-10…"): una franja
/// angosta y oscura, con el texto en una línea. Con destino, toda la franja
/// lleva a él. Sin aviso, nada. Va arriba de la barra ([PublicScaffold]).
class NoticeStrip extends ConsumerWidget {
  const NoticeStrip({super.key});

  static const height = 32.0;

  /// Si hay un aviso para mostrar.
  static bool showsFor(WidgetRef ref) =>
      ref.watch(storeSettingsProvider).value?.notice != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(storeSettingsProvider).value?.notice;
    if (notice == null) return const SizedBox.shrink();
    final palette = context.palette;
    final target = notice.target;
    final text = Text(
      notice.text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: palette.background, fontWeight: FontWeight.w600),
    );
    return Material(
      color: palette.ink,
      child: InkWell(
        onTap: target == null ? null : () => context.go(target.route),
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: text),
          ),
        ),
      ),
    );
  }
}

/// [bar] con el aviso arriba, en el lugar de la barra del [Scaffold]: el aviso
/// toma el espacio de la barra de estado y la barra va debajo.
class NoticeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NoticeAppBar({super.key, required this.bar});

  final PreferredSizeWidget bar;

  @override
  Size get preferredSize =>
      Size.fromHeight(bar.preferredSize.height + NoticeStrip.height);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Material(
        color: context.palette.ink,
        child: const SafeArea(bottom: false, child: NoticeStrip()),
      ),
      MediaQuery.removePadding(context: context, removeTop: true, child: bar),
    ],
  );
}
