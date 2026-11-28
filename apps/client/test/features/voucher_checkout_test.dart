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
import 'package:neils/catalog/product.dart';
import 'package:neils/common/money.dart';
import 'package:neils/orders/orders_providers.dart';
import 'package:neils/orders/quote.dart';
import 'package:neils/rewards/rewards_providers.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/store/store_providers.dart';

import '../fakes.dart';
import '../support.dart';

/// El vale de recompensas en el carrito: elegirlo, verlo en el ticket o
/// como regalo, el aviso cuando no sirve y el pedido con su voucherId.
void main() {
  useBundledFonts();

  const rice = Product(
    id: 'arroz',
    sku: '1001',
    name: 'Arroz extra 5 kg',
    priceCents: 2450,
    stock: 50,
  );
  const mayo = Product(
    id: 'mayo',
    sku: '4410',
    name: 'Mayonesa 1 kg',
    priceCents: 1590,
    stock: 10,
  );

  final tenOff = VoucherOffer(
    id: 'v-10',
    name: 'S/ 10 menos',
    type: 'discountFixed',
    amountCents: 1000,
    minPurchaseCents: 5000,
    expiresAt: DateTime.utc(2027, 3, 3, 17),
  );
  final freeMayo = VoucherOffer(
    id: 'v-mayo',
    name: 'Mayonesa gratis',
    type: 'freeProduct',
    productId: 'mayo',
    quantity: 1,
    expiresAt: DateTime.utc(2027, 3, 3, 17),
  );

  late FakeOrderRepository orders;

  Future<void> pumpCart(
    WidgetTester tester, {
    required int rices,
    List<VoucherOffer> offers = const [],
    Size size = const Size(1000, 1000),
    ThemePreference appearance = ThemePreference.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = FakeAuthRepository()
      ..addAccount('ana@tienda.pe', 'secreta', signedIn: true);
    final catalog = FakeCatalogRepository(productList: const [rice, mayo]);
    // La dirección principal: el carrito la elige sola.
    final addresses = FakeAddressRepository([
      const CustomerAddress(
        id: 'dir-casa',
        kind: AddressKind.home,
        line: 'Av. Arequipa 123, Lince',
        isDefault: true,
      ),
    ]);
    orders = FakeOrderRepository(catalog)
      ..voucherOffers = offers
      ..addressBook = addresses;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appearanceRepositoryProvider.overrideWithValue(
            MemoryAppearanceRepository(appearance),
          ),
          authRepositoryProvider.overrideWithValue(auth),
          userRepositoryProvider.overrideWithValue(FakeUserRepository(auth)),
          addressRepositoryProvider.overrideWithValue(addresses),
          rewardsRepositoryProvider.overrideWithValue(FakeRewardsRepository()),
          catalogRepositoryProvider.overrideWithValue(catalog),
          orderRepositoryProvider.overrideWithValue(orders),
          cartStorageProvider.overrideWithValue(
            MemoryCartStorage(Cart([CartLine(rice, rices)])),
          ),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository()),
        ],
        child: const NeilsApp(),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(NeilsApp)))
        .read(routerProvider)
        .go(Routes.cart);
    await tester.pumpAndSettle();
    // La cotización llega después de la pausa.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String name) async {
    await tester.ensureVisible(find.text('Usar un vale'));
    await tester.tap(find.text('Usar un vale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'en el carrito, Usar un vale aplica el descuento en su propia línea',
    (tester) async {
      await pumpCart(tester, rices: 3, offers: [tenOff]);

      await choose(tester, 'S/ 10 menos');

      expect(orders.quoteVoucherIds.last, 'v-10');
      expect(find.text('Vale: S/ 10 menos'), findsOneWidget);
      expect(find.text('−${formatSoles(1000)}'), findsOneWidget);
      // Solo el vale: sin promociones, no hay línea de descuentos.
      expect(find.text('Descuentos'), findsNothing);
      expect(find.text(formatSoles(6350)), findsWidgets);
    },
  );

  testWidgets('un vale de producto gratis muestra el regalo', (tester) async {
    await pumpCart(tester, rices: 1, offers: [freeMayo]);

    await choose(tester, 'Mayonesa gratis');

    expect(find.text('1 × Mayonesa 1 kg'), findsOneWidget);
    expect(find.text('De tu vale: Mayonesa gratis'), findsOneWidget);
    expect(find.text(formatSoles(2450)), findsWidgets);
  });

  testWidgets('el aviso cuando el vale no sirve', (tester) async {
    await pumpCart(tester, rices: 3, offers: [tenOff]);
    await choose(tester, 'S/ 10 menos');
    expect(find.text('Vale: S/ 10 menos'), findsOneWidget);

    // Con un solo arroz (S/ 24.50), no llega a la compra mínima.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Quitar uno').first);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // El vale se quita, con su aviso (la compra mínima se ve en la lista de
    // vales).
    expect(
      find.text(
        'Quitamos el vale "S/ 10 menos": ya no sirve para este carrito.',
      ),
      findsOneWidget,
    );
    expect(find.text('Vale: S/ 10 menos'), findsNothing);
  });

  testWidgets('si el vale deja de servir, se quita y no vuelve solo', (
    tester,
  ) async {
    await pumpCart(tester, rices: 3, offers: [tenOff]);
    await choose(tester, 'S/ 10 menos');
    expect(find.text('Vale: S/ 10 menos'), findsOneWidget);

    // Con un solo arroz, no llega a la compra mínima: se quita, con aviso.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Quitar uno').first);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Quitamos el vale "S/ 10 menos": ya no sirve para este carrito.',
      ),
      findsOneWidget,
    );

    // Vuelve a llegar a la compra mínima: el vale no se aplica solo.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Agregar uno').first);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Vale: S/ 10 menos'), findsNothing);
    expect(orders.quoteVoucherIds.last, isNull);
    expect(find.text('Usar un vale'), findsOneWidget);
  });

  testWidgets('el pedido manda voucherId', (tester) async {
    await pumpCart(tester, rices: 3, offers: [tenOff]);
    await choose(tester, 'S/ 10 menos');

    await tester.ensureVisible(find.text('Confirmar pedido'));
    await tester.tap(find.text('Confirmar pedido'));
    await tester.pumpAndSettle();

    expect(orders.placedVoucherIds, ['v-10']);
  });

  testWidgets('sin elegir un vale, el pedido no lo manda', (tester) async {
    await pumpCart(tester, rices: 3, offers: [tenOff]);

    await tester.ensureVisible(find.text('Confirmar pedido'));
    await tester.tap(find.text('Confirmar pedido'));
    await tester.pumpAndSettle();

    expect(orders.placedVoucherIds, [null]);
  });

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpCart(
      tester,
      rices: 3,
      offers: [tenOff],
      size: const Size(320, 800),
      appearance: ThemePreference.dark,
    );

    await choose(tester, 'S/ 10 menos');

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Vale: S/ 10 menos'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
