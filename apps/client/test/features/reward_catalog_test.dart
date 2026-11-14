import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/app.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/auth/auth_providers.dart';
import 'package:neils/cart/cart.dart';
import 'package:neils/cart/cart_storage.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/features/rewards/points_format.dart';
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

/// El catálogo de premios y "Mis vales", en Mis recompensas.
void main() {
  useBundledFonts();

  RewardsMe me({int balance = 150}) => RewardsMe(
    enabled: true,
    pointsName: 'puntos',
    balance: balance,
    referralCode: 'K7M2XQ9P',
  );

  RewardCatalogItem item(
    String id,
    String name,
    int cost, {
    int missing = 0,
    bool soldOut = false,
    bool vipOnly = false,
    RewardItemType type = RewardItemType.discountFixed,
  }) => RewardCatalogItem(
    id: id,
    name: name,
    type: type,
    pointsCost: cost,
    missingPoints: missing,
    soldOut: soldOut,
    vipOnly: vipOnly,
    available: missing == 0 && !soldOut && !vipOnly,
  );

  RewardVoucher voucher(
    String code, {
    String name = 'S/ 10 menos',
    RewardVoucherStatus status = RewardVoucherStatus.available,
    required DateTime expiresAt,
  }) => RewardVoucher(
    id: 'v-$code',
    code: code,
    name: name,
    type: RewardItemType.discountFixed,
    amountCents: 1000,
    pointsSpent: 100,
    status: status,
    createdAt: DateTime.utc(2026, 11, 1),
    expiresAt: expiresAt,
  );

  late FakeRewardsRepository rewards;

  Future<void> pumpRewards(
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
          rewardsRepositoryProvider.overrideWithValue(rewards),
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
        .go(Routes.myRewards);
    await tester.pumpAndSettle();
  }

  testWidgets('el catálogo muestra Canjear o cuánto falta', (tester) async {
    rewards = FakeRewardsRepository(
      me: me(),
      catalog: [
        item('i-10', 'S/ 10 menos', 100),
        item('i-mandil', "Mandil Neil's", 500, missing: 350),
        item('i-agotado', 'Taza', 100, soldOut: true),
        item('i-vip', 'Canasta VIP', 100, vipOnly: true),
      ],
    );
    await pumpRewards(tester);

    expect(find.text('Premios'), findsOneWidget);
    for (final name in [
      'S/ 10 menos',
      "Mandil Neil's",
      'Taza',
      'Canasta VIP',
    ]) {
      expect(
        find.text(name, skipOffstage: false),
        findsOneWidget,
        reason: name,
      );
    }
    expect(
      find.widgetWithText(FilledButton, 'Canjear', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Te faltan ${formatPoints(350)} puntos', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Agotado', skipOffstage: false), findsOneWidget);
    expect(find.text('Solo VIP', skipOffstage: false), findsOneWidget);
  });

  testWidgets('canjear pide confirmar y deja el vale en Mis vales', (
    tester,
  ) async {
    rewards = FakeRewardsRepository(
      me: me(),
      catalog: [item('i-10', 'S/ 10 menos', 100)],
    );
    await pumpRewards(tester);

    final redeem = find.widgetWithText(FilledButton, 'Canjear');
    await tester.ensureVisible(redeem);
    await tester.tap(redeem);
    await tester.pumpAndSettle();
    expect(find.text('Canjear S/ 10 menos por 100 puntos'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Canjear'));
    await tester.pump();
    await tester.pump();

    expect(rewards.redeemed, ['i-10']);
    expect(find.text('Listo: tu vale está en Mis vales.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('CANJE1XY', skipOffstage: false), findsOneWidget);
    expect(
      find.text('${formatPoints(50)} puntos', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('el vale disponible muestra su código y Vence en 3 días', (
    tester,
  ) async {
    final now = DateTime.now();
    rewards = FakeRewardsRepository(
      me: me(),
      vouchers: [
        voucher('VALE2345', expiresAt: now.add(const Duration(days: 3))),
        voucher(
          'A2B3C4D5',
          name: 'Mayonesa gratis',
          expiresAt: DateTime.utc(2027, 3, 3, 17),
        ),
        voucher(
          'E6F7G8H9',
          name: 'Taza',
          status: RewardVoucherStatus.used,
          expiresAt: now.add(const Duration(days: 10)),
        ),
        voucher(
          'J9K8M7N6',
          name: 'Gorra',
          status: RewardVoucherStatus.expired,
          expiresAt: now.subtract(const Duration(days: 1)),
        ),
      ],
    );
    await pumpRewards(tester);

    expect(find.text('Mis vales', skipOffstage: false), findsOneWidget);
    expect(find.text('VALE2345', skipOffstage: false), findsOneWidget);
    expect(find.text('Vence en 3 días', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Vence el 3 de marzo de 2027', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Usado', skipOffstage: false), findsOneWidget);
    expect(find.text('Venció', skipOffstage: false), findsOneWidget);
  });

  testWidgets('en oscuro, a 320 px y con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    rewards = FakeRewardsRepository(
      me: me(balance: 40),
      catalog: [
        item(
          'i-mandil',
          "Mandil Neil's de tela, con el logo de la tienda",
          1500,
          missing: 1460,
          vipOnly: true,
          type: RewardItemType.inStorePrize,
        ),
      ],
      vouchers: [
        voucher(
          'VALE2345',
          name: 'Aceite vegetal 1 L gratis para tu próximo pedido',
          expiresAt: DateTime.now().add(const Duration(days: 2)),
        ),
      ],
    );
    await pumpRewards(
      tester,
      size: const Size(320, 800),
      appearance: ThemePreference.dark,
    );

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('VALE2345'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
