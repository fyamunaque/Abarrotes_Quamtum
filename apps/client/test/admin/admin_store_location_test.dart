import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/location/location_providers.dart';
import 'package:neils/session/session.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/store/store_settings.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// /admin/tienda › "Ubicación de la tienda": con el GPS del dispositivo o
/// pegando las coordenadas de Google Maps. Es el origen de "Ver en Maps".
void main() {
  useBundledFonts();

  late FakeStoreRepository store;
  late FakeLocationRepository location;

  setUp(() {
    store = FakeStoreRepository();
    location = FakeLocationRepository(
      point: (latitude: -12.087, longitude: -77.039),
    );
  });

  Future<void> pumpStore(WidgetTester tester, {double width = 1280}) async {
    await pumpPanel(
      tester,
      at: '/admin/tienda',
      role: UserRole.admin,
      width: width,
      overrides: [
        storeRepositoryProvider.overrideWithValue(store),
        locationRepositoryProvider.overrideWithValue(location),
      ],
    );
  }

  Finder coordinates() =>
      find.widgetWithText(TextFormField, 'O pega las coordenadas');

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapAndSettle(tester, find.text('Guardar cambios'));

  testWidgets('salir de Tienda mientras el GPS busca no rompe nada', (
    tester,
  ) async {
    location.gate = Completer<void>();
    final (_, router) = await pumpPanel(
      tester,
      at: '/admin/tienda',
      role: UserRole.admin,
      overrides: [
        storeRepositoryProvider.overrideWithValue(store),
        locationRepositoryProvider.overrideWithValue(location),
      ],
    );
    final gps = find.text('Usar la ubicación de este dispositivo');
    await tester.ensureVisible(gps);
    await tester.tap(gps);
    await tester.pump();

    // Se va antes de que llegue la ubicación.
    router.go('/admin');
    await tester.pumpAndSettle();
    location.gate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('pega las coordenadas y las guarda', (tester) async {
    await pumpStore(tester);

    expect(find.text('Ubicación de la tienda'), findsOneWidget);
    await tester.enterText(coordinates(), ' -12.0853 , -77.0346 ');
    await save(tester);

    final saved = store.saved.single;
    expect((saved.latitude, saved.longitude), (-12.0853, -77.0346));
    // Lo demás, igual.
    expect(saved.address, sampleStore.address);
  });

  testWidgets('mal escritas, lo dice y no guarda', (tester) async {
    await pumpStore(tester);

    for (final text in ['en la esquina', '-12.0853', '-123, 500']) {
      await tester.enterText(coordinates(), text);
      await save(tester);

      expect(
        find.text('Pega las coordenadas como -12.0853, -77.0346'),
        findsOneWidget,
        reason: text,
      );
    }
    expect(store.saved, isEmpty);
  });

  testWidgets('con la ubicación de este dispositivo', (tester) async {
    await pumpStore(tester);

    await tapAndSettle(
      tester,
      find.text('Usar la ubicación de este dispositivo'),
    );
    expect(
      tester.widget<TextFormField>(coordinates()).controller!.text,
      '-12.087, -77.039',
    );
    await save(tester);

    expect(
      (store.saved.single.latitude, store.saved.single.longitude),
      (-12.087, -77.039),
    );
  });

  testWidgets('sin permiso de ubicación, lo dice', (tester) async {
    location.point = null;
    await pumpStore(tester);

    await tapAndSettle(
      tester,
      find.text('Usar la ubicación de este dispositivo'),
    );

    expect(
      find.text('No pudimos leer tu ubicación: revisa el permiso de ubicación'),
      findsOneWidget,
    );
    expect(tester.widget<TextFormField>(coordinates()).controller!.text, '');
  });

  testWidgets('la guardada aparece; vaciarla la borra', (tester) async {
    store = FakeStoreRepository(
      const StoreSettings(
        name: "Neil's Food Services",
        address: 'Av. Arequipa 1234, Lince',
        latitude: -12.087,
        longitude: -77.039,
      ),
    );
    await pumpStore(tester);

    expect(
      tester.widget<TextFormField>(coordinates()).controller!.text,
      '-12.087, -77.039',
    );
    await tester.enterText(coordinates(), '');
    await save(tester);

    expect(
      (store.saved.single.latitude, store.saved.single.longitude),
      (null, null),
    );
  });

  testWidgets('en el teléfono, con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpStore(tester, width: 320);

    await tester.ensureVisible(find.text('Ubicación de la tienda'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
