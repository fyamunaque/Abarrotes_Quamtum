import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/common/money.dart';
import 'package:neils/session/session.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/store/store_settings.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// /admin/tienda › "Delivery": la tarifa con la que el carrito estima el
/// envío y el trabajador ve su sugerencia, con su vista previa.
void main() {
  useBundledFonts();

  late FakeStoreRepository store;

  setUp(() => store = FakeStoreRepository());

  Future<void> pumpStore(WidgetTester tester, {double width = 1280}) async {
    await pumpPanel(
      tester,
      at: '/admin/tienda',
      role: UserRole.admin,
      width: width,
      overrides: [storeRepositoryProvider.overrideWithValue(store)],
    );
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  Future<void> enter(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
  }

  testWidgets('guarda la tarifa', (tester) async {
    await pumpStore(tester);

    expect(find.text('Delivery'), findsOneWidget);
    await enter(tester, 'Tarifa base (S/)', '3.5');
    await enter(tester, 'Por km (S/)', '1,2');
    await enter(tester, 'Ajuste por calles (%)', '140');
    await enter(tester, 'Zona habitual (km, opcional)', '6.5');
    await enter(tester, 'Gratis desde (S/, opcional)', '150');
    await save(tester);

    final saved = store.saved.single;
    expect((saved.deliveryBaseCents, saved.deliveryPerKmCents), (350, 120));
    expect(saved.deliveryRoadFactorPercent, 140);
    expect(saved.deliveryZoneKm, 6.5);
    expect(saved.freeDeliveryFromCents, 15000);
    // Lo demás, igual.
    expect(saved.address, sampleStore.address);
  });

  testWidgets('los rangos', (tester) async {
    await pumpStore(tester);

    await enter(tester, 'Tarifa base (S/)', '101');
    await enter(tester, 'Por km (S/)', '51');
    await enter(tester, 'Ajuste por calles (%)', '99');
    await enter(tester, 'Zona habitual (km, opcional)', '0.4');
    await enter(tester, 'Gratis desde (S/, opcional)', 'cien');
    await save(tester);

    for (final message in [
      'Entre ${formatSoles(0)} y ${formatSoles(10000)}.',
      'Entre ${formatSoles(0)} y ${formatSoles(5000)}.',
      'Entre 100 y 300.',
      'Entre 0.5 y 50 km.',
      'Escribe un monto como 100 o 99.90.',
    ]) {
      expect(find.text(message), findsOneWidget, reason: message);
    }
    expect(store.saved, isEmpty);

    // Vacíos los opcionales: sin zona y sin envío gratis.
    await enter(tester, 'Tarifa base (S/)', '3');
    await enter(tester, 'Por km (S/)', '1');
    await enter(tester, 'Ajuste por calles (%)', '130');
    await enter(tester, 'Zona habitual (km, opcional)', '');
    await enter(tester, 'Gratis desde (S/, opcional)', '');
    await save(tester);
    expect(
      (
        store.saved.single.deliveryZoneKm,
        store.saved.single.freeDeliveryFromCents,
      ),
      (null, null),
    );
  });

  testWidgets('la vista previa usa lo que está en el formulario', (
    tester,
  ) async {
    await pumpStore(tester);

    // Sin tarifa, lo dice.
    expect(
      find.text('Sin tarifa: el carrito dice que la tienda calcula el envío.'),
      findsOneWidget,
    );
    await enter(tester, 'Tarifa base (S/)', '3');
    await enter(tester, 'Por km (S/)', '1.3');

    expect(find.text('A 3 km: ${formatSoles(690)}'), findsOneWidget);
    // Nada se guardó todavía.
    expect(store.saved, isEmpty);
  });

  testWidgets('la guardada aparece en el formulario', (tester) async {
    store = FakeStoreRepository(
      const StoreSettings(
        name: "Neil's Food Services",
        address: 'Av. Arequipa 1234, Lince',
        deliveryBaseCents: 300,
        deliveryPerKmCents: 100,
        deliveryRoadFactorPercent: 130,
        deliveryZoneKm: 7,
        freeDeliveryFromCents: 10000,
      ),
    );
    await pumpStore(tester);

    expect(textOf(tester, 'Tarifa base (S/)'), '3.00');
    expect(textOf(tester, 'Por km (S/)'), '1.00');
    expect(textOf(tester, 'Ajuste por calles (%)'), '130');
    expect(textOf(tester, 'Zona habitual (km, opcional)'), '7');
    expect(textOf(tester, 'Gratis desde (S/, opcional)'), '100.00');
    expect(find.text('A 3 km: ${formatSoles(600)}'), findsOneWidget);
  });

  testWidgets('en el teléfono, con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpStore(tester, width: 320);

    await tester.ensureVisible(find.text('Delivery'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(field('Gratis desde (S/, opcional)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
