import 'package:flutter/material.dart';

import '../../../banners/store_banner.dart';
import '../../../theme/palette.dart';
import '../../catalog/product_photo.dart';

/// La proporción del marco de cada imagen: escritorio 4:1, teléfono 4:3.
double bannerAspectOf(BannerVariant variant) => switch (variant) {
  BannerVariant.desktop => 4,
  BannerVariant.phone => 4 / 3,
};

/// La imagen [variant] de un banner en su marco, completa (sin recortar)
/// sobre el color de fondo; sin imagen, el marco vacío con "Sin imagen".
class BannerThumbnail extends StatelessWidget {
  const BannerThumbnail(
    this.banner, {
    super.key,
    this.variant = BannerVariant.desktop,
  });

  final StoreBanner banner;
  final BannerVariant variant;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final url = ProductPhoto.resolve(banner.imageOf(variant));
    return AspectRatio(
      aspectRatio: bannerAspectOf(variant),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceAlt,
            border: Border.all(color: palette.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: url == null
              ? Center(
                  child: Text(
                    'Sin imagen',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.inkMuted),
                  ),
                )
              : Image.network(
                  url.toString(),
                  fit: BoxFit.contain,
                  semanticLabel: banner.name,
                  // En la web, una URL de otro sitio que no permite descargarla
                  // (CORS) se muestra en un <img>, que no se lleva los toques.
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  // Si no carga, queda el marco con su color.
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
        ),
      ),
    );
  }
}
