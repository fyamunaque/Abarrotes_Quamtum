import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/banners/admin_banner_providers.dart';
import 'package:neils/admin/products/admin_products_providers.dart';
import 'package:neils/admin/products/photo_picker.dart';
import 'package:neils/banners/store_banner.dart';
import 'package:neils/banners/store_link.dart';
import 'package:neils/catalog/catalog_providers.dart';
import 'package:neils/common/api_client.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/session.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// El formulario de un banner: nombre, lugar, a dónde lleva, días, activo y
/// sus dos imágenes.
void main() {
  useBundledFonts();

  late FakeAdminBannerRepository banners;
  late FakePhotoPicker photos;

  setUp(() {
    banners = FakeAdminBannerRepository();
    photos = FakePhotoPicker();
  });

  Future<void> pumpBanners(WidgetTester tester, {double width = 1280}) =>
      pumpPanel(
        tester,
        at: Routes.adminBanners,
        role: UserRole.admin,
        width: width,
        overrides: [
          adminBannerRepositoryProvider.overrideWithValue(banners),
          catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
          adminProductsRepositoryProvider.overrideWithValue(
            FakeAdminProductsRepository([rice, oil]),
          ),
          photoPickerProvider.overrideWithValue(photos),
        ],
      );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  /// Elige [option] en el desplegable [label].
  Future<void> choose(WidgetTester tester, String label, String option) async {
    await tapAndSettle(tester, find.widgetWithText(InputDecorator, label).last);
    await tapAndSettle(tester, find.text(option).last);
  }

  Future<void> openNew(WidgetTester tester) async {
    await tapAndSettle(
      tester,
      find.widgetWithText(FilledButton, 'Nuevo banner'),
    );
    await tester.enterText(field('Nombre'), 'Semana del embutido');
  }

  Future<void> save(WidgetTester tester) async {
    // Sin el foco en un campo: el que se edita se vuelve a poner a la vista
    // y saca el botón de la pantalla de la prueba.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));
  }

  testWidgets('crear con destino categoría y subir la imagen de escritorio', (
    tester,
  ) async {
    await pumpBanners(tester);
    await openNew(tester);

    await choose(tester, 'A dónde lleva', 'Una categoría');
    await choose(tester, 'Categoría', 'Abarrotes');
    await tapAndSettle(tester, find.byTooltip('Subir la imagen de escritorio'));
    expect(find.text('Recomendado: 1920 × 480 px'), findsOneWidget);
    await save(tester);

    final created = banners.saved.single;
    expect(created.name, 'Semana del embutido');
    expect(created.placement, BannerPlacement.carousel);
    expect(
      created.target,
      const StoreLink(StoreLinkType.category, id: 'cat-abarrotes'),
    );
    expect(banners.uploads.single, (
      created.id,
      BannerVariant.desktop,
      'image/png',
    ));
    expect(created.active, isFalse);
    // De vuelta en la lista, con su aviso.
    expect(find.text('Guardaste el banner.'), findsOneWidget);
    expect(find.text('Semana del embutido'), findsOneWidget);
  });

  testWidgets(
    'si falla la imagen de uno nuevo, guardar otra vez no lo duplica',
    (tester) async {
      await pumpBanners(tester);
      await openNew(tester);
      await choose(tester, 'A dónde lleva', 'El catálogo');
      await tapAndSettle(
        tester,
        find.byTooltip('Subir la imagen de escritorio'),
      );
      banners.uploadFailure = const ApiFailure(
        'El archivo no es una imagen',
        status: 400,
      );
      await save(tester);

      // Se creó, pero la imagen no: el formulario sigue abierto con el error.
      expect(find.text('El archivo no es una imagen'), findsOneWidget);
      expect(banners.saved, hasLength(1));

      banners.uploadFailure = null;
      await save(tester);

      expect(banners.saved, hasLength(1));
      expect(banners.saved.single.desktopImageUrl, isNotNull);
      expect(banners.uploads.single.$1, banners.saved.single.id);
      expect(find.text('Guardaste el banner.'), findsOneWidget);
    },
  );

  testWidgets('cada tipo de destino', (tester) async {
    await pumpBanners(tester);

    Future<StoreLink> create(String type, Future<void> Function() fill) async {
      await openNew(tester);
      await choose(tester, 'A dónde lleva', type);
      await fill();
      await save(tester);
      return banners.saved.last.target;
    }

    expect(
      await create('Un producto', () async {
        await tester.enterText(field('Producto'), 'Arroz');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        await tapAndSettle(tester, find.text('Arroz extra 5 kg').last);
      }),
      const StoreLink(StoreLinkType.product, id: 'arroz'),
    );
    expect(
      await create('Las promociones', () async {}),
      const StoreLink(StoreLinkType.promotions),
    );
    expect(
      await create('Una búsqueda', () async {
        await tester.enterText(field('Qué buscar'), 'queso fresco');
      }),
      const StoreLink(StoreLinkType.search, search: 'queso fresco'),
    );
    expect(
      await create('El catálogo', () async {}),
      const StoreLink(StoreLinkType.catalog),
    );
  });

  testWidgets('no se activa sin imagen de escritorio', (tester) async {
    await pumpBanners(tester);
    await openNew(tester);
    await choose(tester, 'A dónde lleva', 'Las promociones');

    final toggle = find.widgetWithText(SwitchListTile, 'Activo');
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNull);
    expect(
      find.text('Sube la imagen de escritorio o pega su URL para activarlo'),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.byTooltip('Subir la imagen de escritorio'));
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNotNull);
    await tapAndSettle(tester, toggle);
    await save(tester);

    expect(banners.saved.single.active, isTrue);
    expect(banners.saved.single.desktopImageUrl, isNotNull);
  });

  testWidgets('hasta antes de desde es un error', (tester) async {
    banners.saved.add(
      const StoreBanner(
        id: 'b-1',
        name: 'Al revés',
        placement: BannerPlacement.carousel,
        target: StoreLink(StoreLinkType.catalog),
        startDay: '2026-12-10',
        endDay: '2026-12-01',
        active: false,
        status: BannerStatus.disabled,
      ),
    );
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Editar Al revés'));
    await save(tester);

    expect(
      find.text('La fecha Hasta no puede ser antes de Desde.'),
      findsOneWidget,
    );
  });

  testWidgets('quitar la imagen de teléfono', (tester) async {
    banners.saved.add(
      const StoreBanner(
        id: 'b-1',
        name: 'Con las dos',
        placement: BannerPlacement.carousel,
        target: StoreLink(StoreLinkType.catalog),
        desktopImageUrl: '/images/banners/b-1/a.jpg',
        phoneImageUrl: '/images/banners/b-1/b.jpg',
      ),
    );
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Editar Con las dos'));
    expect(
      find.text('En el teléfono se verá la de escritorio, más chica.'),
      findsNothing,
    );
    await tapAndSettle(tester, find.byTooltip('Quitar la imagen de teléfono'));
    expect(
      find.text('En el teléfono se verá la de escritorio, más chica.'),
      findsOneWidget,
    );
    await save(tester);

    expect(banners.saved.single.phoneImageUrl, isNull);
    expect(banners.saved.single.desktopImageUrl, isNotNull);
    expect(banners.saved.single.active, isTrue);
  });

  testWidgets('el nombre y el destino son obligatorios', (tester) async {
    await pumpBanners(tester);
    await tapAndSettle(
      tester,
      find.widgetWithText(FilledButton, 'Nuevo banner'),
    );

    await save(tester);

    expect(find.text('Escribe un nombre.'), findsOneWidget);
    expect(find.text('Elige a dónde lleva.'), findsOneWidget);
    expect(banners.saved, isEmpty);
  });

  /// El campo para pegar la URL de la imagen de [which] (escritorio o
  /// teléfono).
  Finder url(String which) =>
      field('O pega la URL de la imagen de $which (opcional)');

  String urlText(WidgetTester tester, String which) =>
      tester.widget<TextFormField>(url(which)).controller!.text;

  Future<void> typeUrl(WidgetTester tester, String which, String text) async {
    await tester.ensureVisible(url(which));
    await tester.pumpAndSettle();
    await tester.enterText(url(which), text);
    await tester.pump();
  }

  const cdn = 'https://cdn.pe/embutidos.jpg';

  testWidgets('crear con la URL de la imagen de escritorio y activarlo', (
    tester,
  ) async {
    await pumpBanners(tester);
    await openNew(tester);
    await choose(tester, 'A dónde lleva', 'Las promociones');

    await typeUrl(tester, 'escritorio', '  $cdn ');
    // La vista previa muestra la URL pegada; en la web, si el sitio no deja
    // descargarla, va en un <img>.
    final preview = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is NetworkImage &&
          (widget.image as NetworkImage).url == cdn,
    );
    expect(preview, findsOneWidget);
    expect(
      (tester.widget<Image>(preview).image as NetworkImage)
          .webHtmlElementStrategy,
      WebHtmlElementStrategy.fallback,
    );
    await tapAndSettle(tester, find.widgetWithText(SwitchListTile, 'Activo'));
    await save(tester);

    final created = banners.saved.single;
    expect((created.desktopImageUrl, created.active), (cdn, true));
    expect(banners.uploads, isEmpty);
  });

  testWidgets(
    'pegar una URL reemplaza la imagen elegida y elegir una vacía la URL',
    (tester) async {
      await pumpBanners(tester);
      await openNew(tester);
      await choose(tester, 'A dónde lleva', 'Las promociones');

      await tapAndSettle(tester, find.byTooltip('Subir la imagen de teléfono'));
      await typeUrl(tester, 'teléfono', cdn);
      await tapAndSettle(
        tester,
        find.byTooltip('Subir la imagen de escritorio'),
      );
      await typeUrl(tester, 'escritorio', cdn);
      await tapAndSettle(
        tester,
        find.byTooltip('Subir la imagen de escritorio'),
      );
      expect(urlText(tester, 'escritorio'), isEmpty);
      await save(tester);

      final created = banners.saved.single;
      expect(created.phoneImageUrl, cdn);
      expect(banners.uploads.single, (
        created.id,
        BannerVariant.desktop,
        'image/png',
      ));
    },
  );

  testWidgets('un banner con URL las muestra y vaciarlas las quita', (
    tester,
  ) async {
    banners.saved.add(
      const StoreBanner(
        id: 'b-1',
        name: 'Con URL',
        placement: BannerPlacement.carousel,
        target: StoreLink(StoreLinkType.catalog),
        desktopImageUrl: 'https://cdn.pe/a.jpg',
        phoneImageUrl: 'https://cdn.pe/b.jpg',
        active: true,
        status: BannerStatus.active,
      ),
    );
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Editar Con URL'));
    expect(urlText(tester, 'escritorio'), 'https://cdn.pe/a.jpg');
    expect(urlText(tester, 'teléfono'), 'https://cdn.pe/b.jpg');

    await typeUrl(tester, 'escritorio', '');
    await typeUrl(tester, 'teléfono', '');
    expect(
      find.text('Sube la imagen de escritorio o pega su URL para activarlo'),
      findsOneWidget,
    );
    await save(tester);

    final saved = banners.saved.single;
    expect(
      (saved.desktopImageUrl, saved.phoneImageUrl, saved.active),
      (null, null, false),
    );
  });

  testWidgets('una URL en lugar de la imagen subida', (tester) async {
    banners.saved.add(
      const StoreBanner(
        id: 'b-1',
        name: 'Subida',
        placement: BannerPlacement.carousel,
        target: StoreLink(StoreLinkType.catalog),
        desktopImageUrl: '/images/banners/b-1/a.jpg',
      ),
    );
    await pumpBanners(tester);

    await tapAndSettle(tester, find.byTooltip('Editar Subida'));
    // La ruta de una imagen subida no es una URL para pegar.
    expect(urlText(tester, 'escritorio'), isEmpty);
    await typeUrl(tester, 'escritorio', cdn);
    await save(tester);

    expect(banners.saved.single.desktopImageUrl, cdn);
    expect(banners.uploads, isEmpty);
  });

  testWidgets('una URL sin https no deja guardar y Quitar la borra', (
    tester,
  ) async {
    await pumpBanners(tester);
    await openNew(tester);
    await choose(tester, 'A dónde lleva', 'Las promociones');

    await typeUrl(tester, 'escritorio', 'cdn.pe/a.jpg');
    await save(tester);
    expect(
      find.text('Escribe una dirección que empiece con https://'),
      findsOneWidget,
    );
    expect(banners.saved, isEmpty);

    await tapAndSettle(
      tester,
      find.byTooltip('Quitar la imagen de escritorio'),
    );
    expect(urlText(tester, 'escritorio'), isEmpty);
    await save(tester);
    expect(banners.saved.single.desktopImageUrl, isNull);
  });

  testWidgets('un enlace que no carga lo dice en el marco', (tester) async {
    await pumpBanners(tester);
    await openNew(tester);

    await typeUrl(tester, 'escritorio', 'https://cdn.pe/no-es-imagen');
    // La carga falla fuera del reloj falso de la prueba.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar la imagen'), findsOneWidget);
  });

  testWidgets('en el teléfono, con el texto al 130 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpBanners(tester, width: 360);

    await tapAndSettle(
      tester,
      find.widgetWithText(FilledButton, 'Nuevo banner'),
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Imagen de teléfono (opcional)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
