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
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/common/money.dart';
import 'package:neils/features/orders/delivery_fee_history.dart';
import 'package:neils/location/location_providers.dart';
import 'package:neils/orders/fulfillment.dart';
import 'package:neils/orders/order.dart';
import 'package:neils/orders/order_repository.dart';
import 'package:neils/orders/order_status.dart';
import 'package:neils/orders/orders_providers.dart';
import 'package:neils/rewards/rewards_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/theme/neils_theme.dart';

import '../fakes.dart';
import '../support.dart';

/// El envío acordado, del lado del cliente: el estimado en el ticket del
/// carrito y, en Mis pedidos, la propuesta de la tienda con Aceptar,
/// Negociar, Cancelar pedido y Recoger en tienda, y el historial.
void main() {
  useBundledFonts();

  const casa = CustomerAddress(
    id: 'dir-casa',
    kind: AddressKind.home,
    line: 'Av. Arequipa 1234, Lince',
    latitude: -12.0853,
    longitude: -77.0346,
    isDefault: true,
  );

  late FakeOrderRepository orders;

  /// La app en [at], con la cuenta de un cliente.
  Future<void> pumpApp(
    WidgetTester tester, {
    required String at,
    Size size = const Size(800, 1400),
    Cart cart = const Cart(),
    void Function(FakeOrderRepository orders)? prepare,
    List<CustomerAddress> saved = const [casa],
    ThemePreference appearance = ThemePreference.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Una app nueva (con sus providers) cada vez, aunque el test monte
    // varias.
    await tester.pumpWidget(const SizedBox());
    final catalog = FakeCatalogRepository();
    final addresses = FakeAddressRepository(saved);
    orders = FakeOrderRepository(catalog)..addressBook = addresses;
    prepare?.call(orders);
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
          cartStorageProvider.overrideWithValue(MemoryCartStorage(cart)),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: const NeilsApp(),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(NeilsApp)))
        .read(routerProvider)
        .go(at);
    await tester.pumpAndSettle();
    // La cotización del carrito espera 400 ms.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  group('el carrito', () {
    final cart = Cart([CartLine(rice, 2)]);
    const items = 2490 * 2;

    testWidgets(
      'el ticket muestra el estimado; sin ubicación, lo calcula la tienda; '
      'fuera de la zona, el aviso',
      (tester) async {
        await pumpApp(
          tester,
          at: Routes.cart,
          cart: cart,
          prepare: (orders) => orders.deliveryEstimate = (
            estimateCents: 620,
            distanceKm: 3.2,
            outsideZone: false,
          ),
        );

        expect(find.text('Envío estimado'), findsOneWidget);
        expect(find.text(formatSoles(620)), findsOneWidget);
        expect(find.text('Lo confirma la tienda.'), findsOneWidget);
        // El total lo suma.
        expect(find.text(formatSoles(items + 620)), findsWidgets);
        // Pidió la cotización con la dirección del carrito.
        expect(orders.quoteAddressIds.last, 'dir-casa');

        await pumpApp(
          tester,
          at: Routes.cart,
          cart: cart,
          prepare: (orders) => orders.deliveryEstimate = (
            estimateCents: null,
            distanceKm: null,
            outsideZone: false,
          ),
        );
        expect(
          find.text('Envío: lo calcula la tienda al recibir tu pedido'),
          findsOneWidget,
        );
        expect(find.text('Envío estimado'), findsNothing);
        expect(find.text(formatSoles(items)), findsWidgets);

        await pumpApp(
          tester,
          at: Routes.cart,
          cart: cart,
          prepare: (orders) => orders.deliveryEstimate = (
            estimateCents: 1450,
            distanceKm: 14.5,
            outsideZone: true,
          ),
        );
        expect(
          find.text(
            'Estás fuera de nuestra zona habitual: la tienda te dirá si '
            'llega y cuánto cuesta',
          ),
          findsOneWidget,
        );
        // Fuera de la zona, sin estimado en el total.
        expect(find.text(formatSoles(items + 1450)), findsNothing);
      },
    );

    testWidgets('con recojo en tienda, nada del envío', (tester) async {
      await pumpApp(
        tester,
        at: Routes.cart,
        cart: cart,
        prepare: (orders) => orders.deliveryEstimate = (
          estimateCents: 620,
          distanceKm: 3.2,
          outsideZone: false,
        ),
      );

      await tester.tap(find.text('Recoger en tienda'));
      await tester.pumpAndSettle();
      expect(find.text('Envío estimado'), findsNothing);
      expect(find.textContaining('Envío'), findsNothing);
      expect(find.text(formatSoles(items)), findsWidgets);
    });

    testWidgets(
      'al cambiar de dirección, no muestra el estimado de la anterior',
      (tester) async {
        const trabajo = CustomerAddress(
          id: 'dir-trabajo',
          kind: AddressKind.work,
          line: 'Av. Javier Prado Este 2465, San Borja',
          latitude: -12.09,
          longitude: -77.0,
        );
        await pumpApp(
          tester,
          at: Routes.cart,
          cart: cart,
          saved: const [casa, trabajo],
          prepare: (orders) =>
              orders.deliveryEstimateFor = (addressId) => switch (addressId) {
                'dir-trabajo' => (
                  estimateCents: 1200,
                  distanceKm: 8.1,
                  outsideZone: false,
                ),
                _ => (estimateCents: 620, distanceKm: 3.2, outsideZone: false),
              },
        );
        expect(find.text(formatSoles(620)), findsOneWidget);

        // La cotización de la otra dirección tarda.
        orders.quoteGate = Completer<void>();
        await tester.tap(find.text('Cambiar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Trabajo'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        expect(orders.quoteAddressIds.last, 'dir-trabajo');
        expect(find.text(formatSoles(620)), findsNothing);
        expect(find.text(formatSoles(items + 620)), findsNothing);
        expect(find.text('Calculando el envío…'), findsOneWidget);

        orders.quoteGate!.complete();
        await tester.pumpAndSettle();
        expect(find.text(formatSoles(1200)), findsOneWidget);
        expect(find.text(formatSoles(items + 1200)), findsWidgets);
      },
    );

    testWidgets('el envío gratis dice Gratis', (tester) async {
      await pumpApp(
        tester,
        at: Routes.cart,
        cart: cart,
        prepare: (orders) => orders.deliveryEstimate = (
          estimateCents: 0,
          distanceKm: 1.2,
          outsideZone: false,
        ),
      );

      expect(find.text('Envío estimado'), findsOneWidget);
      expect(find.text('Gratis'), findsOneWidget);
    });
  });

  group('Mis pedidos', () {
    DeliveryFeeOffer offer(
      String id,
      int cents, {
      bool fromCustomer = false,
      String? comment,
      int minute = 0,
    }) => DeliveryFeeOffer(
      id: id,
      fromCustomer: fromCustomer,
      amountCents: cents,
      comment: comment,
      createdAt: DateTime.utc(2026, 11, 20, 15, minute),
    );

    Order order(
      DeliveryFeeStatus fee, {
      List<DeliveryFeeOffer> offers = const [],
      int counterOffersLeft = 3,
      int feeCents = 0,
    }) => Order(
      id: 'pedido-1',
      number: 1024,
      status: OrderStatus.pendingConfirmation,
      fulfillmentType: FulfillmentType.delivery,
      deliveryAddress: 'Av. Arequipa 1234, Lince',
      deliveryAddressLabel: 'Casa',
      deliveryCode: 'P4R9TW',
      totalCents: 6456,
      createdAt: DateTime.utc(2026, 11, 20, 14),
      lines: const [],
      deliveryFeeStatus: fee,
      deliveryFeeCents: feeCents,
      deliveryFeeOffers: offers,
      counterOffersLeft: counterOffersLeft,
    );

    final proposed = order(
      DeliveryFeeStatus.waitingCustomer,
      offers: [offer('o-1', 620)],
      feeCents: 620,
    );

    Future<void> pumpOrders(
      WidgetTester tester,
      Order mine, {
      Size size = const Size(800, 1400),
      ThemePreference appearance = ThemePreference.light,
    }) => pumpApp(
      tester,
      at: Routes.myOrders,
      size: size,
      appearance: appearance,
      prepare: (orders) => orders.orders.add(mine),
    );

    Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('el total dice + envío por confirmar', (tester) async {
      await pumpOrders(tester, order(DeliveryFeeStatus.toQuote));

      expect(find.text('La tienda está calculando tu envío'), findsOneWidget);
      expect(find.text(formatSoles(6456)), findsWidgets);
      expect(find.text('+ envío por confirmar'), findsWidgets);
      expect(find.text('Aceptar'), findsNothing);
    });

    testWidgets('aceptar el envío', (tester) async {
      await pumpOrders(tester, proposed);

      expect(
        find.text('Envío: ${formatSoles(620)} — responde para seguir'),
        findsOneWidget,
      );
      expect(find.text('Te quedan 3 propuestas'), findsOneWidget);
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Aceptar'));

      expect(orders.feeActions, [('accept', 'pedido-1', 'o-1')]);
      expect(find.text('Envío: ${formatSoles(620)}'), findsOneWidget);
      // Aceptado, el total ya lo suma.
      expect(find.text(formatSoles(6456 + 620)), findsWidgets);
      expect(find.text('+ envío por confirmar'), findsNothing);
      expect(find.text('Aceptar'), findsNothing);
    });

    testWidgets('negociar con monto y comentario', (tester) async {
      await pumpOrders(tester, proposed);

      await tapAndSettle(
        tester,
        find.widgetWithText(OutlinedButton, 'Negociar'),
      );
      final amount = find.widgetWithText(TextFormField, 'Tu propuesta (S/)');
      // Tiene que ser menos que la de la tienda.
      await tester.enterText(amount, '6.20');
      await tapAndSettle(tester, find.text('Enviar propuesta'));
      expect(
        find.text('Tiene que ser menos que ${formatSoles(620)}.'),
        findsOneWidget,
      );
      expect(orders.feeActions, isEmpty);

      await tester.enterText(amount, '5');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Comentario (opcional)'),
        'vivo a 5 cuadras',
      );
      await tapAndSettle(tester, find.text('Enviar propuesta'));

      expect(orders.feeActions, [('counter', 'pedido-1', 'o-1')]);
      expect(orders.counters.single, (500, 'vivo a 5 cuadras'));
      expect(find.text('Esperando a la tienda'), findsOneWidget);
      expect(find.text('Tienda: ${formatSoles(620)}'), findsOneWidget);
      expect(
        find.text('Tú: ${formatSoles(500)}, “vivo a 5 cuadras”'),
        findsOneWidget,
      );
      // Mientras espera, puede cancelar o recoger, no aceptar.
      expect(find.widgetWithText(FilledButton, 'Aceptar'), findsNothing);
      expect(find.text('Cancelar pedido'), findsOneWidget);
      expect(find.text('Recoger en tienda'), findsOneWidget);
    });

    testWidgets('después de 3, solo aceptar, cancelar o recoger', (
      tester,
    ) async {
      await pumpOrders(
        tester,
        order(
          DeliveryFeeStatus.waitingCustomer,
          offers: [
            offer('o-1', 900),
            offer('o-2', 500, fromCustomer: true, minute: 1),
            offer('o-3', 850, minute: 2),
            offer('o-4', 600, fromCustomer: true, minute: 3),
            offer('o-5', 800, minute: 4),
            offer('o-6', 700, fromCustomer: true, minute: 5),
            offer('o-7', 750, minute: 6),
          ],
          counterOffersLeft: 0,
          feeCents: 750,
        ),
      );

      expect(find.text('Negociar'), findsNothing);
      expect(find.textContaining('Te quedan'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Aceptar'), findsOneWidget);
      expect(find.text('Cancelar pedido'), findsOneWidget);
      expect(find.text('Recoger en tienda'), findsOneWidget);
    });

    testWidgets('cancelar y recoger piden confirmar', (tester) async {
      await pumpOrders(tester, proposed);

      await tapAndSettle(tester, find.text('Cancelar pedido'));
      expect(find.text('¿Cancelar el pedido N.º 1024?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Volver'));
      expect(orders.feeActions, isEmpty);

      await tapAndSettle(tester, find.text('Recoger en tienda'));
      expect(find.text('¿Recoger en tienda?'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Recoger en tienda'),
        ),
      );
      expect(orders.feeActions, [('pickup', 'pedido-1', 'o-1')]);
      // Ya es de recojo: sin envío.
      expect(find.text('Recojo en tienda'), findsWidgets);
      expect(find.textContaining('Envío'), findsNothing);
    });

    testWidgets('cancelar el pedido deja el motivo', (tester) async {
      await pumpOrders(tester, proposed);

      await tapAndSettle(tester, find.text('Cancelar pedido'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancelar pedido'),
        ),
      );

      expect(orders.feeActions, [('cancel', 'pedido-1', 'o-1')]);
      expect(find.text('Motivo: No aceptaste el envío'), findsOneWidget);
      expect(find.text('+ envío por confirmar'), findsNothing);
    });

    testWidgets('el historial con las propuestas', (tester) async {
      final offers = [
        offer('o-1', 620),
        offer(
          'o-2',
          500,
          fromCustomer: true,
          comment: 'vivo a 5 cuadras',
          minute: 1,
        ),
        offer('o-3', 550, minute: 2),
      ];
      await pumpOrders(
        tester,
        order(
          DeliveryFeeStatus.waitingCustomer,
          offers: offers,
          counterOffersLeft: 2,
          feeCents: 550,
        ),
      );

      expect(find.text('Tienda: ${formatSoles(620)}'), findsOneWidget);
      expect(
        find.text('Tú: ${formatSoles(500)}, “vivo a 5 cuadras”'),
        findsOneWidget,
      );
      expect(find.text('Tienda: ${formatSoles(550)}'), findsOneWidget);
      expect(find.text('Te quedan 2 propuestas'), findsOneWidget);

      // En el panel, el cliente es "Cliente".
      await tester.pumpWidget(
        MaterialApp(
          theme: neilsTheme(),
          home: Scaffold(body: DeliveryFeeHistory(offers, forCustomer: false)),
        ),
      );
      expect(
        find.text('Cliente: ${formatSoles(500)}, “vivo a 5 cuadras”'),
        findsOneWidget,
      );
    });

    testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpOrders(
        tester,
        order(
          DeliveryFeeStatus.waitingCustomer,
          offers: [
            offer('o-1', 620),
            offer(
              'o-2',
              500,
              fromCustomer: true,
              comment: 'vivo a 5 cuadras',
              minute: 1,
            ),
            offer('o-3', 550, minute: 2),
          ],
          counterOffersLeft: 2,
          feeCents: 550,
        ),
        size: const Size(320, 1600),
        appearance: ThemePreference.dark,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Cancelar pedido'), findsOneWidget);
    });
  });

  test('un rechazo se manda como cancel o pickup', () {
    expect(DeliveryFeeRejection.cancel.name, 'cancel');
    expect(DeliveryFeeRejection.pickup.name, 'pickup');
  });
}
