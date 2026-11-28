import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/app.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/auth/auth_providers.dart';
import 'package:neils/cart/cart.dart';
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/features/rewards/points_format.dart';
import 'package:neils/orders/fulfillment.dart';
import 'package:neils/orders/order.dart';
import 'package:neils/orders/order_status.dart';
import 'package:neils/orders/orders_providers.dart';
import 'package:neils/rewards/rewards.dart';
import 'package:neils/rewards/rewards_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';

import '../fakes.dart';
import '../support.dart';

/// "Mis recompensas" y los puntos en la tienda: el saldo, el historial, el
/// código para invitar, el carrito y Mis pedidos.
void main() {
  useBundledFonts();

  const rice = Product(
    id: 'arroz',
    sku: '1001',
    name: 'Arroz extra 5 kg',
    priceCents: 2450,
    stock: 50,
  );

  RewardsMe me({
    bool enabled = true,
    int balance = 1250,
    bool canSetReferrer = true,
  }) => RewardsMe(
    enabled: enabled,
    pointsName: 'puntos',
    balance: balance,
    referralCode: 'K7M2XQ9P',
    expiresAt: DateTime.utc(2027, 3, 3, 17),
    canSetReferrer: canSetReferrer,
  );

  late FakeRewardsRepository rewards;
  late FakeOrderRepository orders;

  Future<GoRouter> pumpStore(
    WidgetTester tester, {
    String at = Routes.myRewards,
    Session session = const SignedOut(),
    Size size = const Size(390, 900),
    ThemePreference appearance = ThemePreference.light,
    Cart cart = const Cart(),
    int pointsEstimate = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final catalog = FakeCatalogRepository(productList: const [rice]);
    orders = FakeOrderRepository(catalog)..pointsEstimate = pointsEstimate;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appearanceRepositoryProvider.overrideWithValue(
            MemoryAppearanceRepository(appearance),
          ),
          sessionProvider.overrideWith(() => TestSession(session)),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository()
              ..addAccount('ana@tienda.pe', 'secreta', signedIn: true),
          ),
          rewardsRepositoryProvider.overrideWithValue(rewards),
          catalogRepositoryProvider.overrideWithValue(catalog),
          orderRepositoryProvider.overrideWithValue(orders),
          cartStorageProvider.overrideWithValue(MemoryCartStorage(cart)),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: const NeilsApp(),
      ),
    );
    final router = ProviderScope.containerOf(
      tester.element(find.byType(NeilsApp)),
    ).read(routerProvider)..go(at);
    await tester.pumpAndSettle();
    return router;
  }

  final ana = signedInAs(UserRole.customer);

  setUp(() => rewards = FakeRewardsRepository(me: me()));

  testWidgets('muestra el saldo y cuándo vencen', (tester) async {
    await pumpStore(tester, session: ana);

    expect(
      find.text('${formatPoints(1250)} puntos', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'vencen el 3 de marzo de 2027 si no compras ni canjeas antes',
      ),
      findsOneWidget,
    );
  });

  testWidgets('el historial con el número de pedido y el motivo', (
    tester,
  ) async {
    rewards = FakeRewardsRepository(
      me: me(),
      entries: [
        RewardEntry(
          id: 'e3',
          points: 20,
          kind: RewardEntryKind.earned,
          orderNumber: 1024,
          createdAt: DateTime.utc(2026, 11, 13, 15),
        ),
        RewardEntry(
          id: 'e2',
          points: -10,
          kind: RewardEntryKind.adjusted,
          reason: 'Corrección',
          createdAt: DateTime.utc(2026, 11, 12, 15),
        ),
        RewardEntry(
          id: 'e1',
          points: 50,
          kind: RewardEntryKind.earned,
          reason: 'Por tu primer pedido',
          createdAt: DateTime.utc(2026, 11, 11, 15),
        ),
      ],
    );
    await pumpStore(tester, session: ana);

    for (final text in [
      'Pedido N.º 1024',
      '+20',
      'Corrección',
      '−10',
      'Por tu primer pedido',
      '+50',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('Ver más trae los movimientos siguientes', (tester) async {
    rewards = FakeRewardsRepository(
      me: me(),
      entries: [
        for (var i = 25; i >= 1; i--)
          RewardEntry(
            id: 'e$i',
            points: i,
            kind: RewardEntryKind.earned,
            orderNumber: 1000 + i,
            createdAt: DateTime.utc(2026, 11, 1).add(Duration(hours: i)),
          ),
      ],
    );
    await pumpStore(tester, session: ana);
    expect(find.text('Pedido N.º 1001', skipOffstage: false), findsNothing);

    await tester.ensureVisible(find.text('Ver más'));
    await tester.tap(find.text('Ver más'));
    await tester.pumpAndSettle();

    expect(find.text('Pedido N.º 1001', skipOffstage: false), findsOneWidget);
    expect(find.text('Ver más'), findsNothing);
  });

  testWidgets('Copiar el código para invitar', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpStore(tester, session: ana);

    expect(find.text('K7M2XQ9P'), findsOneWidget);
    await tester.ensureVisible(find.text('Copiar'));
    await tester.tap(find.text('Copiar'));
    await tester.pump();

    expect(copied, 'K7M2XQ9P');
    expect(find.text('Copiamos tu código'), findsOneWidget);
  });

  testWidgets('escribir el código de quien te invitó', (tester) async {
    await pumpStore(tester, session: ana);
    final field = find.widgetWithText(TextField, 'Código de quien te invitó');

    await tester.ensureVisible(field);
    await tester.enterText(field, 'zzzz2222');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ese código no existe'), findsOneWidget);

    await tester.enterText(field, ' beto2345 ');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(rewards.referrers.last, 'BETO2345');
    // Ya no se puede cambiar: el campo se va.
    expect(field, findsNothing);
    expect(find.text('Guardamos quién te invitó.'), findsOneWidget);
  });

  testWidgets('sin poder elegir quién te invitó, no se pide el código', (
    tester,
  ) async {
    rewards = FakeRewardsRepository(me: me(canSetReferrer: false));
    await pumpStore(tester, session: ana);

    expect(
      find.widgetWithText(TextField, 'Código de quien te invitó'),
      findsNothing,
    );
  });

  group('dónde se entra', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Menú'));
      await tester.pumpAndSettle();
    }

    testWidgets('encendidas, en el menú y en Mi cuenta', (tester) async {
      final router = await pumpStore(tester, at: Routes.home, session: ana);

      await openMenu(tester);
      await tester.tap(find.text('Mis recompensas'));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        Routes.myRewards,
      );

      router.go(Routes.myAccount);
      await tester.pumpAndSettle();
      expect(find.text('Mis recompensas'), findsOneWidget);
      expect(
        find.text('${formatPoints(1250)} puntos', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('apagadas, ni en el menú ni en Mi cuenta', (tester) async {
      rewards = FakeRewardsRepository(me: me(enabled: false));
      final router = await pumpStore(tester, at: Routes.home, session: ana);

      await openMenu(tester);
      expect(find.text('Mis recompensas'), findsNothing);

      router.go(Routes.myAccount);
      await tester.pumpAndSettle();
      expect(find.text('Mis recompensas'), findsNothing);

      // Por la dirección, lo dice.
      router.go(Routes.myRewards);
      await tester.pumpAndSettle();
      expect(
        find.text('Las recompensas no están disponibles por ahora.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('sin cuenta, /recompensas lleva al ingreso', (tester) async {
    final router = await pumpStore(tester);

    expect(router.routerDelegate.currentConfiguration.uri.path, Routes.login);
  });

  testWidgets('el carrito dice cuántos puntos ganas', (tester) async {
    await pumpStore(
      tester,
      at: Routes.cart,
      session: ana,
      cart: const Cart([CartLine(rice, 2)]),
      pointsEstimate: 45,
    );
    // La cotización espera 400 ms.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.text('Con este pedido ganas unos 45 puntos al recibirlo.'),
      findsOneWidget,
    );
  });

  testWidgets('Mis pedidos dice Ganaste 20 puntos en un entregado', (
    tester,
  ) async {
    final router = await pumpStore(tester, at: Routes.home, session: ana);
    orders.orders.add(
      Order(
        id: 'pedido-2',
        number: 1023,
        status: OrderStatus.delivered,
        fulfillmentType: FulfillmentType.delivery,
        deliveryAddress: 'Av. Arequipa 5904, Lince',
        totalCents: 24500,
        createdAt: DateTime.utc(2026, 11, 2, 15),
        lines: const [],
        pointsEarned: 20,
      ),
    );

    router.go(Routes.myOrders);
    await tester.pumpAndSettle();

    expect(find.text('Ganaste 20 puntos'), findsOneWidget);
  });

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    rewards = FakeRewardsRepository(
      me: me(balance: 1234567),
      entries: [
        RewardEntry(
          id: 'e1',
          points: -1500,
          kind: RewardEntryKind.adjusted,
          reason: 'Corrección por un pedido entregado dos veces',
          createdAt: DateTime.utc(2026, 11, 12, 15),
        ),
      ],
    );
    await pumpStore(
      tester,
      session: ana,
      size: const Size(320, 800),
      appearance: ThemePreference.dark,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('K7M2XQ9P'), findsOneWidget);
    await tester.ensureVisible(find.text(signedPoints(-1500)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
