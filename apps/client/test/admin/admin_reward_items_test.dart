import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/admin/products/admin_products_providers.dart';
import 'package:neils/admin/rewards/admin_rewards.dart';
import 'package:neils/admin/rewards/admin_rewards_providers.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/catalog/product.dart';
import 'package:neils/rewards/rewards.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/staff_permission.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// Recompensas en el panel: el catálogo de premios, Entregar vale y anular
/// un vale desde la ficha del cliente.
void main() {
  useBundledFonts();

  const mayo = Product(
    id: 'mayo',
    name: 'Mayonesa 1 kg',
    sku: 'MAY-1KG',
    priceCents: 1590,
    stock: 20,
    category: groceries,
  );

  AdminRewardVoucher voucher({
    String id = 'v-1',
    String code = 'K7M2XQ9P',
    String name = "Mandil Neil's",
    RewardItemType type = RewardItemType.inStorePrize,
    RewardVoucherStatus status = RewardVoucherStatus.available,
  }) => AdminRewardVoucher(
    id: id,
    code: code,
    name: name,
    type: type,
    status: status,
    pointsSpent: 300,
    expiresAt: DateTime.utc(2027, 3, 3, 17),
    customerName: 'Ana Quispe',
    customerEmail: 'ana@tienda.pe',
  );

  late FakeAdminRewardsRepository repository;

  setUp(() {
    repository = FakeAdminRewardsRepository(
      items: [
        const AdminRewardItem(
          id: 'i-10',
          name: 'S/ 10 menos',
          type: RewardItemType.discountFixed,
          pointsCost: 100,
          amountCents: 1000,
          voucherValidityDays: 30,
          redeemed: 4,
        ),
      ],
      customers: [
        AdminRewardCustomerDetail(
          userId: 'u-ana',
          name: 'Ana Quispe',
          email: 'ana@tienda.pe',
          balance: 30,
          referralCode: 'ANA23456',
          entries: const [],
          vouchers: [voucher()],
        ),
      ],
      vouchers: [voucher()],
    );
  });

  Future<GoRouter> pumpRewards(
    WidgetTester tester, {
    String at = Routes.adminRewardItems,
    Set<StaffPermission>? permissions,
    double width = 1280,
    ThemePreference appearance = ThemePreference.light,
  }) async => (await pumpPanel(
    tester,
    at: at,
    width: width,
    permissions: permissions,
    overrides: [
      adminRewardsRepositoryProvider.overrideWithValue(repository),
      adminProductsRepositoryProvider.overrideWithValue(
        FakeAdminProductsRepository([mayo]),
      ),
      appearanceRepositoryProvider.overrideWithValue(
        MemoryAppearanceRepository(appearance),
      ),
    ],
  )).$2;

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    // Lo que se escribió puede estar todavía llevando su campo a la vista.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> newItem(WidgetTester tester, String typeLabel) async {
    await tapAndSettle(tester, find.text('Nuevo premio'));
    await tapAndSettle(
      tester,
      find.byType(DropdownButtonFormField<RewardItemType>),
    );
    await tapAndSettle(tester, find.text(typeLabel).last);
  }

  group('el catálogo', () {
    testWidgets('lista los premios con su costo y sus canjes', (tester) async {
      await pumpRewards(tester);

      expect(find.text('S/ 10 menos'), findsWidgets);
      expect(find.text('Descuento fijo'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('crea un premio de cada tipo', (tester) async {
      await pumpRewards(tester);

      await newItem(tester, 'Descuento fijo');
      await tester.enterText(field('Nombre'), 'S/ 5 menos');
      await tester.enterText(field('Puntos que cuesta'), '50');
      await tester.enterText(field('Descuento (S/)'), '5');
      await tester.enterText(field('Compra mínima (S/, opcional)'), '30');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      await newItem(tester, 'Descuento por porcentaje');
      await tester.enterText(field('Nombre'), '10 % menos');
      await tester.enterText(field('Puntos que cuesta'), '200');
      await tester.enterText(field('Porcentaje'), '10');
      await tester.enterText(field('Tope (S/, opcional)'), '15');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      await newItem(tester, 'Producto gratis');
      await tester.enterText(field('Nombre'), 'Mayonesa gratis');
      await tester.enterText(field('Puntos que cuesta'), '150');
      await tester.enterText(field('Producto'), 'mayo');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.widgetWithText(ListTile, 'Mayonesa 1 kg'),
      );
      await tester.enterText(field('Cuántos'), '1');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      await newItem(tester, 'Premio en tienda');
      await tester.enterText(field('Nombre'), "Mandil Neil's");
      await tester.enterText(field('Puntos que cuesta'), '300');
      await tester.enterText(field('Stock (opcional)'), '20');
      await tester.enterText(field('Límite por cliente (opcional)'), '1');
      await tapAndSettle(tester, find.text('Solo clientes VIP'));
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      final saved = repository.savedItems;
      expect(
        [for (final item in saved) item.type],
        [
          RewardItemType.discountFixed,
          RewardItemType.discountPercent,
          RewardItemType.freeProduct,
          RewardItemType.inStorePrize,
        ],
      );
      expect(
        (saved[0].pointsCost, saved[0].amountCents, saved[0].minPurchaseCents),
        (50, 500, 3000),
      );
      expect((saved[1].percent, saved[1].maxDiscountCents), (10, 1500));
      expect((saved[2].productId, saved[2].quantity), ('mayo', 1));
      expect(
        (saved[3].stock, saved[3].perCustomerLimit, saved[3].vipOnly),
        (20, 1, true),
      );
      // Los días del vale vienen propuestos.
      expect(saved.every((item) => item.voucherValidityDays == 30), isTrue);
      // Cada uno manda solo los campos de su tipo.
      expect(saved[0].toBody(creating: true).containsKey('percent'), isFalse);
      expect(saved[3].toBody(creating: true).containsKey('amount'), isFalse);
    });

    testWidgets('la foto por URL', (tester) async {
      await pumpRewards(tester);

      await newItem(tester, 'Premio en tienda');
      await tester.enterText(field('Nombre'), "Mandil Neil's");
      await tester.enterText(field('Puntos que cuesta'), '300');
      await tester.enterText(
        field('O pega la URL de una imagen (opcional)'),
        'https://example.com/mandil.jpg',
      );
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      expect(
        repository.savedItems.single.imageUrl,
        'https://example.com/mandil.jpg',
      );
    });
  });

  group('los vales', () {
    testWidgets('Entregar vale con el código', (tester) async {
      await pumpRewards(
        tester,
        at: Routes.adminRewardDeliver,
        permissions: {StaffPermission.rewardsDeliver},
      );

      await tester.enterText(field('Código del vale'), ' k7m2 xq9p ');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Buscar'));

      expect(find.text("Mandil Neil's"), findsOneWidget);
      expect(find.text('Ana Quispe · ana@tienda.pe'), findsOneWidget);
      expect(find.text('Disponible'), findsOneWidget);

      await tapAndSettle(
        tester,
        find.widgetWithText(FilledButton, 'Marcar entregado'),
      );

      expect(repository.delivered, ['v-1']);
      expect(find.text('Entregado'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Marcar entregado'),
        findsNothing,
      );
    });

    testWidgets('un vale de descuento no se entrega en tienda', (tester) async {
      repository.voucherList
        ..clear()
        ..add(voucher(name: 'S/ 10 menos', type: RewardItemType.discountFixed));
      await pumpRewards(
        tester,
        at: Routes.adminRewardDeliver,
        permissions: {StaffPermission.rewardsDeliver},
      );

      await tester.enterText(field('Código del vale'), 'K7M2XQ9P');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Buscar'));

      expect(
        find.text('Este vale se usa en un pedido: no se entrega en la tienda.'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'Marcar entregado'),
        findsNothing,
      );
    });

    testWidgets('un código que no existe lo dice', (tester) async {
      await pumpRewards(
        tester,
        at: Routes.adminRewardDeliver,
        permissions: {StaffPermission.rewardsDeliver},
      );

      await tester.enterText(field('Código del vale'), 'ZZZZZZZZ');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Buscar'));

      expect(find.text('Vale no encontrado'), findsOneWidget);
    });

    testWidgets('anular pide motivo', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardCustomers);
      await tapAndSettle(tester, find.text('Ana Quispe').first);

      expect(find.text('K7M2XQ9P'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.widgetWithText(TextButton, 'Anular vale'),
      );
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Anular'));
      expect(
        find.text('Escribe el motivo (al menos 5 caracteres).'),
        findsOneWidget,
      );
      expect(repository.cancelled, isEmpty);

      await tester.enterText(field('Motivo'), 'Lo pidió el cliente');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Anular'));

      expect(repository.cancelled, [('v-1', 'Lo pidió el cliente')]);
      expect(find.text('Anulado'), findsOneWidget);
    });

    testWidgets('sin rewards.manage, no se anula', (tester) async {
      await pumpRewards(
        tester,
        at: Routes.adminRewardCustomers,
        permissions: {StaffPermission.rewardsView},
      );
      await tapAndSettle(tester, find.text('Ana Quispe').first);

      expect(find.text('K7M2XQ9P'), findsOneWidget);
      expect(find.text('Anular vale'), findsNothing);
    });

    testWidgets('Entregar vale solo con rewards.deliver', (tester) async {
      // Solo ver: sin la pestaña, y la ruta dice que no tiene acceso.
      final router = await pumpRewards(
        tester,
        at: Routes.adminRewards,
        permissions: {StaffPermission.rewardsView},
      );
      expect(find.text('Entregar vale'), findsNothing);
      router.go(Routes.adminRewardDeliver);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      expect(find.textContaining('No tienes acceso'), findsWidgets);
    });

    testWidgets('con solo rewards.deliver, Recompensas abre Entregar vale', (
      tester,
    ) async {
      final router = await pumpRewards(
        tester,
        at: Routes.adminRewards,
        permissions: {StaffPermission.rewardsDeliver},
      );

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        Routes.adminRewardDeliver,
      );
      expect(field('Código del vale'), findsOneWidget);
      // Sus otras pestañas no se ven.
      expect(find.text('Resumen'), findsNothing);
      expect(find.text('Reglas'), findsNothing);
    });

    testWidgets('en oscuro y a 320 px', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpRewards(
        tester,
        at: Routes.adminRewardDeliver,
        width: 320,
        appearance: ThemePreference.dark,
      );

      await tester.enterText(field('Código del vale'), 'K7M2XQ9P');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Buscar'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('el catálogo en oscuro y a 320 px', (tester) async {
      await pumpRewards(tester, width: 320, appearance: ThemePreference.dark);

      expect(tester.takeException(), isNull);
      expect(find.text('S/ 10 menos'), findsWidgets);
    });
  });
}
