import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_client.dart';

/// Abre un enlace fuera de la app (p. ej. una ruta en Google Maps): en el
/// teléfono, en la app que lo atienda; en la web, en otra pestaña.
abstract interface class ExternalLinks {
  /// Lanza [ApiFailure] con un mensaje para la persona si no se pudo.
  Future<void> open(Uri uri);
}

/// [ExternalLinks] con el paquete url_launcher.
class UrlLauncherExternalLinks implements ExternalLinks {
  const UrlLauncherExternalLinks();

  @override
  Future<void> open(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) throw const ApiFailure('No se pudo abrir el enlace.');
  }
}

/// Abrir enlaces. Los tests lo reemplazan por uno que solo los anota.
final externalLinksProvider = Provider<ExternalLinks>(
  (ref) => const UrlLauncherExternalLinks(),
);
