import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/session/session.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/store/store_settings.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// /admin/tienda › "Aviso de arriba": un texto opcional que va arriba de la
/// barra de la tienda y lleva a un lugar de la tienda.
void main() {
  useBundledFonts();

  late FakeStoreRepository store;

  setUp(() => store = FakeStoreRepository());

  Future<void> pumpStore(WidgetTester tester) async {
    await pumpPanel(
      tester,
      at: '/admin/tienda',
      role: UserRole.admin,
      overrides: [
        storeRepositoryProvider.overrideWithValue(store),
        catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
      ],
    );
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tapAndSettle(tester, find.text('Guardar cambios'));
  }

  const text = 'Usa el código VERANO-10 y ahorra 10% en tu primer pedido';

  testWidgets('guardar el aviso con su destino', (tester) async {
    await pumpStore(tester);

    expect(find.text('Aviso de arriba'), findsOneWidget);
    await tester.ensureVisible(field('Texto del aviso (opcional)'));
    await tester.enterText(field('Texto del aviso (opcional)'), text);
    await tapAndSettle(
      tester,
      find.widgetWithText(InputDecorator, 'A dónde lleva (opcional)').last,
    );
    await tapAndSettle(tester, find.text('Las promociones').last);
    await save(tester);

    expect(store.saved.single.notice, (
      text: text,
      target: const StoreLink(StoreLinkType.promotions),
    ));
  });

  testWidgets('sin destino', (tester) async {
    await pumpStore(tester);

    await tester.ensureVisible(field('Texto del aviso (opcional)'));
    await tester.enterText(
      field('Texto del aviso (opcional)'),
      'Atendemos hasta las 8 pm',
    );
    await save(tester);

    expect(store.saved.single.notice, (
      text: 'Atendemos hasta las 8 pm',
      target: null,
    ));
  });

  testWidgets('vaciar el texto quita el aviso', (tester) async {
    store = FakeStoreRepository(
      const StoreSettings(
        name: "Neil's Food Services",
        address: 'Av. Arequipa 1234, Lince',
        notice: (text: text, target: StoreLink(StoreLinkType.catalog)),
      ),
    );
    await pumpStore(tester);

    expect(
      tester
          .widget<TextFormField>(field('Texto del aviso (opcional)'))
          .controller!
          .text,
      text,
    );
    await tester.ensureVisible(field('Texto del aviso (opcional)'));
    await tester.enterText(field('Texto del aviso (opcional)'), '  ');
    await save(tester);

    expect(store.saved.single.notice, isNull);
  });

  testWidgets('el texto va hasta 120', (tester) async {
    await pumpStore(tester);

    await tester.ensureVisible(field('Texto del aviso (opcional)'));
    await tester.enterText(field('Texto del aviso (opcional)'), 'x' * 121);
    await save(tester);

    expect(find.text('Como máximo 120 caracteres.'), findsOneWidget);
    expect(store.saved, isEmpty);
  });
}
