import 'dart:async';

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
import 'package:neils/cart/cart_address_provider.dart';
import 'package:neils/cart/cart_provider.dart';
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/location/location_providers.dart';
import 'package:neils/orders/fulfillment.dart';
import 'package:neils/orders/orders_providers.dart';
import 'package:neils/rewards/rewards_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';

import '../fakes.dart';
import '../support.dart';

/// El carrito con las direcciones guardadas: elige la principal, "Cambiar"
/// elige otra, sin direcciones el formulario va en el carrito, el pedido
/// manda `addressId` y Mis pedidos muestra la copia.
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
  late FakeOrderRepository orders;
  late ProviderContainer container;

  setUp(() {
    addresses = FakeAddressRepository([casa, trabajo]);
  });

  Future<void> pumpCart(
    WidgetTester tester, {
    Size size = const Size(1000, 1100),
    ThemePreference appearance = ThemePreference.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final catalog = FakeCatalogRepository();
    orders = FakeOrderRepository(catalog)..addressBook = addresses;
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
          locationRepositoryProvider.overrideWithValue(
            FakeLocationRepository(point: (latitude: -12.1, longitude: -77.02)),
          ),
          rewardsRepositoryProvider.overrideWithValue(FakeRewardsRepository()),
          catalogRepositoryProvider.overrideWithValue(catalog),
          orderRepositoryProvider.overrideWithValue(orders),
          cartStorageProvider.overrideWithValue(
            MemoryCartStorage(const Cart()),
          ),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: const NeilsApp(),
      ),
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(NeilsApp)),
    );
    container.read(routerProvider).go(Routes.cart);
    container.read(cartProvider.notifier).add(rice, 2);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder confirmButton() => find.text('Confirmar pedido');

  testWidgets('el carrito elige la principal y la muestra', (tester) async {
    await pumpCart(tester);

    expect(find.text('Dirección de entrega'), findsOneWidget);
    expect(find.text('Casa'), findsOneWidget);
    expect(find.text('Av. Arequipa 1234, Lince, Dpto 402'), findsOneWidget);
    expect(find.text('Frente al parque'), findsOneWidget);
    expect(find.text('Trabajo'), findsNothing);
    expect(find.text('Cambiar'), findsOneWidget);
    // Ya no se escribe a mano.
    expect(
      find.widgetWithText(TextFormField, 'Dirección de entrega'),
      findsNothing,
    );
  });

  testWidgets('Cambiar elige otra', (tester) async {
    await pumpCart(tester);

    await tapAndSettle(tester, find.text('Cambiar'));
    expect(find.text('¿A dónde lo llevamos?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Trabajo'));

    expect(find.text('¿A dónde lo llevamos?'), findsNothing);
    expect(find.text('Av. Javier Prado Este 2465, San Borja'), findsOneWidget);
    expect(find.text('Av. Arequipa 1234, Lince, Dpto 402'), findsNothing);
    expect(container.read(cartAddressProvider), 'dir-trabajo');

    await tapAndSettle(tester, confirmButton());
    expect(orders.deliveries.single, (FulfillmentType.delivery, 'dir-trabajo'));
  });

  testWidgets(
    'si la lista todavía carga al confirmar, el pedido va a la elegida',
    (tester) async {
      await pumpCart(tester);
      await tapAndSettle(tester, find.text('Cambiar'));
      await tapAndSettle(tester, find.text('Trabajo'));

      // Sale del carrito y vuelve: la lista se pide de nuevo y tarda.
      addresses.listGate = Completer<void>();
      container.read(routerProvider).go(Routes.catalog);
      await tester.pumpAndSettle();
      container.read(routerProvider).go(Routes.cart);
      // Mientras carga, el indicador gira: sin pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(confirmButton());
      await tester.pump();
      await tester.tap(confirmButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(orders.deliveries.single, (
        FulfillmentType.delivery,
        'dir-trabajo',
      ));
      addresses.listGate!.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Cambiar › Agregar dirección la elige', (tester) async {
    await pumpCart(tester);

    await tapAndSettle(tester, find.text('Cambiar'));
    await tapAndSettle(tester, find.text('Agregar dirección'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dirección'),
      'Jr. Lima 5, Barranco',
    );
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

    expect(find.text('Jr. Lima 5, Barranco'), findsOneWidget);
    expect(container.read(cartAddressProvider), 'dir-1');
  });

  testWidgets('sin direcciones, el formulario va en el carrito y el pedido '
      'la usa', (tester) async {
    addresses = FakeAddressRepository();
    await pumpCart(tester);

    // Sin dirección no se pide.
    await tapAndSettle(tester, confirmButton());
    expect(find.text('Agrega una dirección de entrega'), findsOneWidget);
    expect(orders.tokens, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dirección'),
      'Jr. Lima 5, Barranco',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Referencia (opcional)'),
      'Portón verde',
    );
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

    // Queda guardada (la primera, la principal) y el carrito la muestra.
    expect(addresses.saved.single.line, 'Jr. Lima 5, Barranco');
    expect(find.text('Jr. Lima 5, Barranco'), findsOneWidget);
    expect(find.text('Cambiar'), findsOneWidget);

    await tapAndSettle(tester, confirmButton());
    expect(orders.deliveries.single, (FulfillmentType.delivery, 'dir-1'));
  });

  testWidgets('el pedido manda addressId', (tester) async {
    await pumpCart(tester);

    await tapAndSettle(tester, confirmButton());

    expect(orders.deliveries.single, (FulfillmentType.delivery, 'dir-casa'));
    final order = orders.orders.single;
    expect(order.deliveryAddress, 'Av. Arequipa 1234, Lince');
    expect(order.deliveryAddressLabel, 'Casa');
    // Después de pedir, se olvida la elegida.
    expect(container.read(cartAddressProvider), isNull);
  });

  testWidgets('con recojo en tienda no va dirección', (tester) async {
    await pumpCart(tester);

    await tapAndSettle(tester, find.text('Recoger en tienda'));
    expect(find.text('Dirección de entrega'), findsNothing);
    expect(find.text('Cambiar'), findsNothing);
    await tapAndSettle(tester, confirmButton());

    expect(orders.deliveries.single, (FulfillmentType.pickup, null));
  });

  testWidgets('Mis pedidos muestra la dirección con su detalle y su '
      'referencia', (tester) async {
    await pumpCart(tester);

    await tapAndSettle(tester, confirmButton());

    expect(
      find.text('Casa · Av. Arequipa 1234, Lince, Dpto 402'),
      findsOneWidget,
    );
    expect(find.text('Referencia: Frente al parque'), findsOneWidget);
  });

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpCart(
      tester,
      size: const Size(320, 800),
      appearance: ThemePreference.dark,
    );

    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, find.text('Cambiar'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin direcciones, a 320 px y con el texto al 130 %', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addresses = FakeAddressRepository();
    await pumpCart(tester, size: const Size(320, 800));

    expect(find.widgetWithText(TextFormField, 'Dirección'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
