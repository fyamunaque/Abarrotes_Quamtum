import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:neils/admin/banners/admin_banner_providers.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/features/admin/promotions/admin_banners_screen.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';
import 'package:neils/session/staff_permission.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// Promociones › Banners: los de la portada, por lugar, con su estado, su
/// destino y su orden.
void main() {
  useBundledFonts();

  late FakeAdminBannerRepository banners;

  StoreBanner banner(
    String id,
    String name, {
    BannerPlacement placement = BannerPlacement.carousel,
    int position = 0,
    StoreLink target = const StoreLink(StoreLinkType.promotions),
    BannerStatus status = BannerStatus.active,
    String? startDay,
    String? endDay,
    bool targetMissing = false,
    bool image = true,
  }) => StoreBanner(
    id: id,
    name: name,
    placement: placement,
    position: position,
    target: target,
    status: status,
    active: status != BannerStatus.disabled,
    startDay: startDay,
    endDay: endDay,
    targetMissing: targetMissing,
    desktopImageUrl: image ? '/images/banners/$id/a.jpg' : null,
  );

  setUp(() {
    banners = FakeAdminBannerRepository([
      banner(
        'b-1',
        'Semana del embutido',
        target: const StoreLink(StoreLinkType.category, id: 'cat-abarrotes'),
        startDay: '2026-11-23',
        endDay: '2026-11-30',
      ),
      banner(
        'b-2',
        'Arroz de oferta',
        position: 1,
        target: const StoreLink(StoreLinkType.product, id: 'arroz'),
        status: BannerStatus.scheduled,
        startDay: '2026-12-01',
      ),
      banner(
        'b-3',
        'Delivery a tu negocio',
        placement: BannerPlacement.middle,
        target: const StoreLink(StoreLinkType.search, search: 'queso'),
        status: BannerStatus.disabled,
        image: false,
      ),
    ]);
  });

  Future<GoRouter> pumpBanners(
    WidgetTester tester, {
    double width = 1280,
    Set<StaffPermission>? permissions,
  }) async {
    final (_, router) = await pumpPanel(
      tester,
      at: Routes.adminBanners,
      role: UserRole.admin,
      permissions: permissions,
      width: width,
      overrides: [
        adminBannerRepositoryProvider.overrideWithValue(banners),
        catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
      ],
    );
    return router;
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('la pestaña Banners en Promociones', (tester) async {
    await pumpBanners(tester);

    expect(find.byType(AdminBannersScreen), findsOneWidget);
    expect(find.text('Promociones'), findsWidgets);
    expect(find.text('Códigos'), findsOneWidget);
    expect(find.text('Banners'), findsWidgets);
    expect(find.text('Nuevo banner'), findsOneWidget);
  });

  testWidgets('los dos grupos con su estado y su destino', (tester) async {
    await pumpBanners(tester);

    expect(find.text('Carrusel'), findsOneWidget);
    expect(find.text('Intermedio'), findsOneWidget);
    for (final text in [
      'Semana del embutido',
      'Categoría: Abarrotes',
      'Activo',
      'Arroz de oferta',
      'Producto: Arroz extra 5 kg',
      'Programado',
      'Delivery a tu negocio',
      'Búsqueda: queso',
      'Apagado',
      'Sin fechas',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // El carrusel va antes que el intermedio, y en su orden.
    final first = tester.getTopLeft(find.text('Semana del embutido')).dy;
    final second = tester.getTopLeft(find.text('Arroz de oferta')).dy;
    final middle = tester.getTopLeft(find.text('Delivery a tu negocio')).dy;
    expect(first < second && second < middle, isTrue);
    expect(find.text('Sin imagen'), findsOneWidget);
  });

  testWidgets('la miniatura de una URL de otro sitio', (tester) async {
    const cdn = 'https://cdn.pe/embutidos.jpg';
    banners.saved
      ..clear()
      ..add(
        const StoreBanner(
          id: 'b-9',
          name: 'Con URL',
          placement: BannerPlacement.carousel,
          target: StoreLink(StoreLinkType.promotions),
          desktopImageUrl: cdn,
        ),
      );
    await pumpBanners(tester);

    // En la web, si el sitio no deja descargarla, va en un <img>.
    final image = tester.widget<Image>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is NetworkImage &&
            (widget.image as NetworkImage).url == cdn,
      ),
    );
    expect(
      (image.image as NetworkImage).webHtmlElementStrategy,
      WebHtmlElementStrategy.fallback,
    );
  });

  testWidgets('un lugar sin banners lo dice', (tester) async {
    banners.saved.removeWhere((b) => b.placement == BannerPlacement.middle);
    await pumpBanners(tester);

    expect(find.text('Todavía no hay banners aquí.'), findsOneWidget);
  });

  testWidgets('su destino ya no existe', (tester) async {
    banners.saved[0] = banner(
      'b-1',
      'Semana del embutido',
      target: const StoreLink(StoreLinkType.category, id: 'cat-borrada'),
      targetMissing: true,
    );
    await pumpBanners(tester);

    expect(find.text('Su destino ya no existe'), findsOneWidget);
  });

  testWidgets('subir y bajar cambian el orden', (tester) async {
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Subir Arroz de oferta'));

    final (placement, ids) = banners.reorders.single;
    expect(placement, BannerPlacement.carousel);
    expect(ids, ['b-2', 'b-1']);
    expect(
      tester.getTopLeft(find.text('Arroz de oferta')).dy,
      lessThan(tester.getTopLeft(find.text('Semana del embutido')).dy),
    );
    // El primero no sube y el último no baja.
    expect(
      tester
          .widget<IconButton>(
            find
                .ancestor(
                  of: find.byIcon(Icons.arrow_upward),
                  matching: find.byType(IconButton),
                )
                .first,
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('borrar pide confirmación', (tester) async {
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Borrar Semana del embutido'));
    expect(find.text('¿Borrar Semana del embutido?'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Borrar'));

    expect(banners.saved.map((b) => b.id), ['b-2', 'b-3']);
    expect(find.text('Semana del embutido'), findsNothing);
  });

  testWidgets('sin promotions.manage, sin acceso', (tester) async {
    final router = await pumpBanners(
      tester,
      permissions: {StaffPermission.ordersView},
    );

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      Routes.adminNoAccess,
    );
  });

  testWidgets('en el teléfono, con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpBanners(tester, width: 360);

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Delivery a tu negocio'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
