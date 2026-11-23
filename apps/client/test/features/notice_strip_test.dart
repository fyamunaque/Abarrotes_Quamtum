import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/admin/orders/admin_orders_providers.dart';
import 'package:neils/app.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/features/shared/notice_strip.dart';
import 'package:neils/router/router.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/session_provider.dart';
import 'package:neils/store/store_providers.dart';
import 'package:neils/store/store_settings.dart';

import '../admin/panel_support.dart';
import '../fakes.dart';
import '../support.dart';

/// El aviso de arriba de la tienda: una franja arriba de la barra, que lleva
/// a su destino.
void main() {
  useBundledFonts();

  const withNotice = StoreSettings(
    name: "Neil's Food Services",
    address: 'Av. Arequipa 1234, Lince',
    notice: (
      text: 'Usa el código VERANO-10 y ahorra 10% en tu primer pedido',
      target: StoreLink(StoreLinkType.promotions),
    ),
  );

  Future<GoRouter> pumpStore(
    WidgetTester tester, {
    StoreSettings store = withNotice,
    Size size = const Size(1280, 900),
    String at = Routes.catalog,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(() => TestSession(const SignedOut())),
          catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
          storeRepositoryProvider.overrideWithValue(FakeStoreRepository(store)),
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

  const text = 'Usa el código VERANO-10 y ahorra 10% en tu primer pedido';

  testWidgets('el aviso aparece arriba de la barra y lleva a su destino', (
    tester,
  ) async {
    final router = await pumpStore(tester);

    expect(find.text(text), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(NoticeStrip)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(AppBar)).dy),
    );
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      Routes.promotions,
    );
  });

  testWidgets('sin destino, no lleva a ningún lado', (tester) async {
    final router = await pumpStore(
      tester,
      store: const StoreSettings(
        name: "Neil's Food Services",
        address: 'Av. Arequipa 1234, Lince',
        notice: (text: 'Atendemos hasta las 8 pm', target: null),
      ),
    );

    await tester.tap(find.text('Atendemos hasta las 8 pm'));
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, Routes.catalog);
  });

  testWidgets('sin aviso, no ocupa lugar', (tester) async {
    await pumpStore(tester, store: sampleStore);

    expect(find.byType(NoticeStrip), findsNothing);
    expect(tester.getTopLeft(find.byType(AppBar)).dy, 0);
  });

  testWidgets('en el panel no aparece', (tester) async {
    await pumpPanel(
      tester,
      at: '/admin/pedidos',
      overrides: [
        storeRepositoryProvider.overrideWithValue(
          FakeStoreRepository(withNotice),
        ),
        adminOrdersRepositoryProvider.overrideWithValue(
          FakeAdminOrdersRepository(const []),
        ),
      ],
    );

    expect(find.text(text), findsNothing);
  });

  testWidgets('a 320 px, una línea', (tester) async {
    await pumpStore(tester, size: const Size(320, 700));

    final strip = tester.getSize(find.byType(NoticeStrip));
    expect(strip.height, NoticeStrip.height);
    expect(tester.takeException(), isNull);
  });
}
