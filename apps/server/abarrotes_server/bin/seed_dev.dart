import 'dart:io';

import 'package:abarrotes_server/src/dev/dev_seed.dart';
import 'package:abarrotes_server/src/generated/serverpod.dart';

/// Carga el catálogo y los pedidos de ejemplo en la base de development:
///
/// ```powershell
/// dart run bin/seed_dev.dart
/// ```
///
/// Se niega en cualquier otro modo. El catálogo se completa (agrega lo que
/// falta, sin tocar lo que ya hay), los productos de ejemplo sin foto reciben
/// la suya (`assets/seed/products`) y los pedidos se saltan si el cliente de
/// ejemplo ya tiene.
///
/// Con `--reiniciar`, los pedidos de ejemplo se vuelven a generar con fechas
/// hasta hoy, y los vencimientos de ejemplo se fechan desde hoy: así una demo
/// arranca como recién cargada. Los pedidos de otras cuentas no se tocan.
Future<void> main(List<String> args) async {
  const resetFlag = '--reiniciar';
  final reset = args.contains(resetFlag);
  final pod = Serverpod([
    for (final arg in args)
      if (arg != resetFlag) arg,
  ]);
  if (pod.runMode != ServerpodRunMode.development) {
    stderr.writeln(
      'El seed solo corre en development (el modo es ${pod.runMode}).',
    );
    exitCode = 1;
    return;
  }

  final (
    products,
    photos,
    orders,
    rewards,
    addresses,
    storeLocation,
  ) = await pod.withSession(
    (session) async => (
      await seedDevData(session),
      await seedDevPhotos(session),
      reset ? await resetDevOrders(session) : await seedDevOrders(session),
      await seedDevRewards(session),
      await seedDevAddresses(session),
      await seedDevStoreLocation(session),
    ),
    enableLogging: false,
  );
  stdout
    ..writeln(
      products == 0
          ? 'Catálogo: ya estaba completo, no se agregó nada.'
          : 'Catálogo: se agregaron $products productos de ejemplo.',
    )
    ..writeln(
      photos == 0
          ? 'Fotos: los productos de ejemplo ya tenían foto.'
          : 'Fotos: se les puso foto a $photos productos de ejemplo.',
    )
    ..writeln(switch ((orders, reset)) {
      (0, _) =>
        'Pedidos: el cliente de ejemplo ya tiene pedidos, no se '
            'agregó nada. Para generarlos de nuevo: --reiniciar.',
      (_, true) =>
        'Pedidos: $orders pedidos de ejemplo generados de nuevo, '
            'hasta hoy.',
      _ => 'Pedidos: $orders pedidos de ejemplo en los últimos 30 días.',
    })
    ..writeln(switch (rewards) {
      (rules: 0, items: 0) =>
        'Recompensas: ya estaban configuradas, no se agregó nada.',
      (:final rules, :final items) =>
        'Recompensas: encendidas, con $rules reglas y $items premios de '
            'ejemplo.',
    })
    ..writeln(
      addresses == 0
          ? 'Direcciones: el cliente de ejemplo ya tenía las suyas.'
          : 'Direcciones: Casa y Trabajo, con su ubicación, para el cliente '
                'de ejemplo.',
    )
    ..writeln(
      storeLocation
          ? 'Tienda: la ubicación de ejemplo (-12.0870, -77.0390) y la tarifa '
                'de delivery (S/ 3.00 + S/ 1.00 por km, zona de 7 km, gratis '
                'desde S/ 100), lo que le faltaba.'
          : 'Tienda: ya tenía su ubicación y su tarifa, no se tocaron.',
    );
  await pod.shutdown(exitProcess: false);
}
