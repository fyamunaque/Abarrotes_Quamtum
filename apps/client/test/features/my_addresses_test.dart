import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/addresses/address.dart';
import 'package:neils/addresses/address_providers.dart';
import 'package:neils/app.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/auth/auth_providers.dart';
import 'package:neils/cart/cart.dart';
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/location/location_providers.dart';
import 'package:neils/orders/orders_providers.dart';
import 'package:neils/rewards/rewards_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';

import '../fakes.dart';
import '../support.dart';

/// Mi cuenta › Mis direcciones: la lista, agregar con la ubicación del GPS,
/// editar, marcar como principal y borrar.
void main() {
  useBundledFonts();

  const casa = CustomerAddress(
    id: 'dir-casa',
    kind: AddressKind.home,
    line: 'Av. Arequipa 1234, Lince',
    details: 'Dpto 402',
    reference: 'Frente al parque',
    latitude: -12.0853,
    longitude: -77.0346,
    isDefault: true,
  );
  const trabajo = CustomerAddress(
    id: 'dir-trabajo',
    kind: AddressKind.work,
    line: 'Av. Javier Prado Este 2465, San Borja',
  );

  late FakeAddressRepository addresses;
  late FakeLocationRepository location;

  setUp(() {
    addresses = FakeAddressRepository([casa, trabajo]);
    location = FakeLocationRepository(
      point: (latitude: -12.0889, longitude: -77.0018),
    );
  });

  Future<void> pumpAddresses(
    WidgetTester tester, {
    Size size = const Size(390, 900),
    ThemePreference appearance = ThemePreference.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final catalog = FakeCatalogRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appearanceRepositoryProvider.overrideWithValue(
            MemoryAppearanceRepository(appearance),
          ),
          sessionProvider.overrideWith(
            () => TestSession(signedInAs(UserRole.customer)),
          ),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository()
              ..addAccount('ana@tienda.pe', 'secreta', signedIn: true),
          ),
          addressRepositoryProvider.overrideWithValue(addresses),
          locationRepositoryProvider.overrideWithValue(location),
          rewardsRepositoryProvider.overrideWithValue(FakeRewardsRepository()),
          catalogRepositoryProvider.overrideWithValue(catalog),
          orderRepositoryProvider.overrideWithValue(
            FakeOrderRepository(catalog),
          ),
          cartStorageProvider.overrideWithValue(
            MemoryCartStorage(const Cart()),
          ),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: const NeilsApp(),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(NeilsApp)))
        .read(routerProvider)
        .go(Routes.myAddresses);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('lista las direcciones con la principal primero', (tester) async {
    await pumpAddresses(tester);

    expect(find.text('Mis direcciones'), findsWidgets);
    final casaTop = tester.getTopLeft(find.text('Casa')).dy;
    final trabajoTop = tester.getTopLeft(find.text('Trabajo')).dy;
    expect(casaTop, lessThan(trabajoTop));
    expect(find.text('Principal'), findsOneWidget);
    expect(find.text('Av. Arequipa 1234, Lince, Dpto 402'), findsOneWidget);
    expect(find.text('Frente al parque'), findsOneWidget);
    expect(find.text('Ubicación guardada'), findsOneWidget);
    expect(find.text('Sin ubicación'), findsOneWidget);
  });

  testWidgets('agrega una con la ubicación del GPS', (tester) async {
    await pumpAddresses(tester);

    await tapAndSettle(tester, find.text('Agregar dirección'));
    await tapAndSettle(tester, find.text('Otra'));
    await tester.enterText(field('Nombre'), 'Casa de mamá');
    await tester.enterText(field('Dirección'), 'Jr. Lima 5, Barranco');
    await tester.enterText(
      field('Departamento, piso o interior (opcional)'),
      'Casa 2',
    );
    await tester.enterText(field('Referencia (opcional)'), 'Portón verde');
    await tapAndSettle(tester, find.text('Usar mi ubicación actual'));
    expect(find.text('Ubicación guardada'), findsWidgets);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

    final sent = addresses.sent.single;
    expect(sent.kind, AddressKind.other);
    expect(sent.name, 'Casa de mamá');
    expect(sent.line, 'Jr. Lima 5, Barranco');
    expect(sent.details, 'Casa 2');
    expect(sent.reference, 'Portón verde');
    expect((sent.latitude, sent.longitude), (-12.0889, -77.0018));
    expect(find.text('Casa de mamá'), findsOneWidget);
  });

  testWidgets('sin permiso de ubicación, lo dice y guarda igual', (
    tester,
  ) async {
    location.point = null;
    await pumpAddresses(tester);

    await tapAndSettle(tester, find.text('Agregar dirección'));
    await tester.enterText(field('Dirección'), 'Jr. Lima 5, Barranco');
    await tapAndSettle(tester, find.text('Usar mi ubicación actual'));
    expect(
      find.text('No pudimos leer tu ubicación: revisa el permiso de ubicación'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

    expect(addresses.sent.single.hasLocation, isFalse);
  });

  testWidgets('edita, marca como principal y borra', (tester) async {
    await pumpAddresses(tester);

    // Editar Trabajo.
    await tapAndSettle(tester, find.byTooltip('Editar Trabajo'));
    await tester.enterText(
      field('Departamento, piso o interior (opcional)'),
      'Piso 3',
    );
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));
    expect(addresses.sent.single.details, 'Piso 3');

    // Marcarla como principal.
    await tapAndSettle(tester, find.byTooltip('Marcar Trabajo como principal'));
    expect(
      addresses.saved.firstWhere((a) => a.id == 'dir-trabajo').isDefault,
      isTrue,
    );

    // Borrar Casa, con confirmación.
    await tapAndSettle(tester, find.byTooltip('Borrar Casa'));
    expect(find.text('¿Borrar Casa?'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Borrar'));
    expect(addresses.saved.map((a) => a.id), ['dir-trabajo']);
    expect(find.text('Casa'), findsNothing);
  });

  testWidgets('Otra pide nombre', (tester) async {
    await pumpAddresses(tester);

    await tapAndSettle(tester, find.text('Agregar dirección'));
    await tapAndSettle(tester, find.text('Otra'));
    await tester.enterText(field('Dirección'), 'Jr. Lima 5');
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

    expect(find.text('Escribe un nombre para esta dirección.'), findsOneWidget);
    expect(addresses.sent, isEmpty);
  });

  testWidgets('Mi cuenta lleva a Mis direcciones', (tester) async {
    await pumpAddresses(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(NeilsApp)),
    ).read(routerProvider);
    router.go(Routes.myAccount);
    await tester.pumpAndSettle();

    await tapAndSettle(tester, find.text('Mis direcciones'));

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      Routes.myAddresses,
    );
  });

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpAddresses(
      tester,
      size: const Size(320, 800),
      appearance: ThemePreference.dark,
    );

    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, find.text('Agregar dirección'));
    await tapAndSettle(tester, find.text('Otra'));
    expect(tester.takeException(), isNull);
  });
}
