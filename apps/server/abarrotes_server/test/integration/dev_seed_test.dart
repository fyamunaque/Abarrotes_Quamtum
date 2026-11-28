import 'dart:io';
import 'dart:math';

// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:abarrotes_server/src/common/store_time.dart';
import 'package:abarrotes_server/src/dev/dev_seed.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:abarrotes_server/src/inventory/stock_alerts.dart';
import 'package:abarrotes_server/src/products/product_images.dart';
import 'package:abarrotes_server/src/promotions/promotion_rules.dart';
import 'package:abarrotes_server/src/stats/providers/expiring_products_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/fulfillment_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/low_stock_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/order_status_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/overview_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/sales_report_provider.dart';
import 'package:abarrotes_server/src/stats/providers/top_products_report_provider.dart';
import 'package:abarrotes_server/src/stats/stats_routes.dart';
import 'package:image/image.dart' as img;
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import '../support/http_harness.dart';
import '../support/staff_setup.dart';
import '../support/test_tokens.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late RsaKeyPair google;

  setUpAll(() => google = generateRsaKeyPair());

  withServerpod('Seed de desarrollo', (sessionBuilder, _) {
    test('carga categorías y productos, con una promoción vigente y uno '
        'agotado', () async {
      final session = sessionBuilder.build();

      final created = await seedDevData(session, now: () => testNow);

      expect(created, 25);
      expect(
        [for (final c in await Category.db.find(session)) c.name]..sort(),
        [
          'Abarrotes',
          'Bebidas',
          'Carnes y embutidos',
          'Cuidado personal',
          'Frutas y verduras',
          'Limpieza',
          'Lácteos y huevos',
          'Panadería',
          'Snacks y dulces',
        ],
      );
      // Ninguna categoría queda vacía en la tienda.
      for (final category in await Category.db.find(session)) {
        expect(
          await Product.db.count(
            session,
            where: (product) => product.categoryId.equals(category.id),
          ),
          greaterThanOrEqualTo(1),
          reason: category.name,
        );
      }
      expect(
        await Product.db.count(
          session,
          where: (product) => product.currentStock.equals(0),
        ),
        1,
      );
      final promotions = await Promotion.db.find(
        session,
        where: (promotion) => activePromotionWhere(promotion, testNow),
      );
      expect(promotions, hasLength(1));
      expect(promotions.single.promoPriceCents, 890);
    });

    test('cada categoría de ejemplo tiene su descripción', () async {
      final session = sessionBuilder.build();
      await seedDevData(session, now: () => testNow);

      final categories = await Category.db.find(session);
      expect(categories, hasLength(9));
      for (final category in categories) {
        expect(category.description, isNotNull, reason: category.name);
        expect(category.description!.length, lessThanOrEqualTo(80));
      }
      final dairy = categories.singleWhere(
        (category) => category.name == 'Lácteos y huevos',
      );
      expect(dairy.description, 'Leches, yogures, quesos y huevos');
    });

    test('correrlo de nuevo no duplica nada', () async {
      final session = sessionBuilder.build();
      await seedDevData(session, now: () => testNow);

      expect(await seedDevData(session, now: () => testNow), 0);
      expect(await Product.db.count(session), 25);
      expect(await Category.db.count(session), 9);
      expect(await Promotion.db.count(session), 1);
    });

    test('el seed deja las recompensas encendidas con sus reglas', () async {
      final session = sessionBuilder.build();

      // Sin el catálogo, el premio del producto gratis no entra.
      expect(await seedDevRewards(session, now: () => testNow), (
        rules: 3,
        items: 2,
      ));
      // Correrlo de nuevo no duplica nada ni toca lo que ya está.
      expect(await seedDevRewards(session, now: () => testNow), (
        rules: 0,
        items: 0,
      ));

      final settings = (await RewardSettings.db.find(session)).single;
      expect(settings.enabled, isTrue);
      expect(settings.inactivityMonths, 12);
      expect(settings.vipMultiplierPercent, 150);
      final rules = {
        for (final rule in await RewardRule.db.find(session)) rule.name: rule,
      };
      expect(rules.keys, {
        '10 puntos por cada S/ 100',
        'Primer pedido',
        'Referidos',
      });
      final purchase = rules['10 puntos por cada S/ 100']!;
      expect(
        (purchase.type, purchase.pointsPerStep, purchase.stepCents),
        (RewardRuleType.purchase, 10, 10000),
      );
      expect(
        (rules['Primer pedido']!.milestone, rules['Primer pedido']!.points),
        (RewardMilestone.firstOrder, 50),
      );
      expect(
        (rules['Referidos']!.inviterPoints, rules['Referidos']!.inviteePoints),
        (100, 100),
      );
    });

    test('el cliente de ejemplo tiene Casa y Trabajo, una vez', () async {
      final session = sessionBuilder.build();

      expect(await seedDevAddresses(session), 2);
      expect(await seedDevAddresses(session), 0);

      final customer = (await User.db.findFirstRow(
        session,
        where: (user) => user.firebaseUid.equals('seed-cliente-demo'),
      ))!;
      // La dirección del perfil ya está en la libreta.
      expect(customer.address, isNull);
      final addresses = await CustomerAddress.db.find(
        session,
        where: (address) => address.userId.equals(customer.id),
        orderBy: (address) => address.line,
      );
      expect(
        [
          for (final a in addresses)
            (a.kind, a.line, a.details, a.isDefault, a.latitude, a.longitude),
        ],
        [
          (
            AddressKind.home,
            'Av. Arequipa 1234, Lince',
            'Dpto 402',
            true,
            -12.0853,
            -77.0346,
          ),
          (
            AddressKind.work,
            'Av. Javier Prado Este 2465, San Borja',
            'Piso 3',
            false,
            -12.0889,
            -77.0018,
          ),
        ],
      );
    });

    test('la tienda de ejemplo tiene su ubicación, sin pisar otra', () async {
      final session = sessionBuilder.build();

      expect(await seedDevStoreLocation(session), isTrue);
      final store = (await StoreSettings.db.findFirstRow(session))!;
      expect((store.latitude, store.longitude), (-12.087, -77.039));

      await StoreSettings.db.updateRow(
        session,
        store.copyWith(latitude: -12.1, longitude: -77.0),
      );
      expect(await seedDevStoreLocation(session), isFalse);
      final kept = (await StoreSettings.db.findFirstRow(session))!;
      expect((kept.latitude, kept.longitude), (-12.1, -77.0));
    });

    test(
      'la tienda de ejemplo trae su tarifa, sin pisar una que ya está',
      () async {
        final session = sessionBuilder.build();
        // Una tienda con su ubicación pero sin tarifa: suma solo la tarifa.
        await StoreSettings.db.insertRow(
          session,
          StoreSettings(
            name: "Neil's Food Services",
            address: 'Av. Arequipa 1234, Lince',
            latitude: -12.1,
            longitude: -77.0,
          ),
        );

        expect(await seedDevStoreLocation(session), isTrue);
        final store = (await StoreSettings.db.findFirstRow(session))!;
        expect((store.latitude, store.longitude), (-12.1, -77.0));
        expect(
          (
            store.deliveryBaseCents,
            store.deliveryPerKmCents,
            store.deliveryRoadFactorPercent,
            store.deliveryZoneMeters,
            store.freeDeliveryFromCents,
          ),
          (300, 100, 130, 7000, 10000),
        );

        // Con una tarifa puesta (aunque sea solo la base), no la toca.
        await StoreSettings.db.updateRow(
          session,
          store.copyWith(
            deliveryBaseCents: 500,
            deliveryPerKmCents: 0,
            deliveryZoneMeters: null,
            freeDeliveryFromCents: null,
          ),
        );
        expect(await seedDevStoreLocation(session), isFalse);
        final kept = (await StoreSettings.db.findFirstRow(session))!;
        expect(
          (
            kept.deliveryBaseCents,
            kept.deliveryPerKmCents,
            kept.deliveryZoneMeters,
            kept.freeDeliveryFromCents,
          ),
          (500, 0, null, null),
        );
      },
    );

    test('el seed deja tres premios de ejemplo', () async {
      final session = sessionBuilder.build();
      await seedDevData(session, now: () => testNow);

      expect(await seedDevRewards(session, now: () => testNow), (
        rules: 3,
        items: 3,
      ));
      expect(await seedDevRewards(session, now: () => testNow), (
        rules: 0,
        items: 0,
      ));

      final items = {
        for (final item in await RewardItem.db.find(session)) item.name: item,
      };
      expect(items.keys, {
        'S/ 10 menos',
        'Aceite vegetal 1 L gratis',
        "Mandil Neil's",
      });
      final discount = items['S/ 10 menos']!;
      expect(
        (discount.type, discount.amountCents, discount.pointsCost),
        (RewardItemType.discountFixed, 1000, 100),
      );
      final oil = items['Aceite vegetal 1 L gratis']!;
      final aceite = await Product.db.findFirstRow(
        session,
        where: (product) => product.sku.equals('ACE-1L'),
      );
      expect(
        (oil.type, oil.productId, oil.quantity, oil.pointsCost),
        (RewardItemType.freeProduct, aceite!.id, 1, 150),
      );
      final apron = items["Mandil Neil's"]!;
      expect(
        (apron.type, apron.pointsCost, apron.stock),
        (RewardItemType.inStorePrize, 300, 20),
      );
    });

    test('cada producto de ejemplo tiene su foto en los assets', () {
      for (final file in Directory(devPhotosFolder).listSync()) {
        if (!file.path.endsWith('.jpg')) continue;
        final photo = img.decodeJpg(File(file.path).readAsBytesSync())!;
        expect(
          max(photo.width, photo.height),
          lessThanOrEqualTo(800),
          reason: file.path,
        );
        expect(photo.exif.isEmpty, isTrue, reason: file.path);
      }
      expect(
        Directory(devPhotosFolder).listSync().where(
          (file) => file.path.endsWith('.jpg'),
        ),
        hasLength(25),
      );
    });

    test(
      'pone las fotos solo a los productos de ejemplo sin foto, una vez',
      () async {
        final session = sessionBuilder.build();
        await seedDevData(session, now: () => testNow);
        // Alguien ya le puso otra foto al arroz.
        final arroz = await Product.db.findFirstRow(
          session,
          where: (product) => product.sku.equals('ARR-5KG'),
        );
        await Product.db.updateRow(
          session,
          arroz!.copyWith(imageUrl: 'https://cdn.tienda.pe/arroz.jpg'),
        );

        expect(await seedDevPhotos(session), 24);
        expect(await seedDevPhotos(session), 0);

        final products = await Product.db.find(session);
        expect(
          products.where((product) => product.imageUrl == null),
          isEmpty,
        );
        final aceite = products.firstWhere((p) => p.sku == 'ACE-1L');
        expect(aceite.imageUrl, startsWith('/images/products/${aceite.id}/'));
        expect(
          (await Product.db.findById(session, arroz.id!))!.imageUrl,
          'https://cdn.tienda.pe/arroz.jpg',
        );
        // La foto guardada es la del asset.
        final file = aceite.imageUrl!.split('/').last;
        expect(
          await ProductImages().read(session, aceite.id.toString(), file),
          File('$devPhotosFolder/ACE-1L.jpg').readAsBytesSync(),
        );
      },
    );

    test(
      'completa una base con el catálogo viejo, sin tocar lo que hay',
      () async {
        final session = sessionBuilder.build();
        final dairy = await Category.db.insertRow(
          session,
          Category(name: 'Lácteos'),
        );
        await Category.db.insertRow(session, Category(name: 'Snacks'));
        // Un producto del seed que alguien editó y dio de baja.
        await Product.db.insertRow(
          session,
          Product(
            name: 'Leche evaporada (editada)',
            sku: 'LEC-400',
            priceCents: 999,
            currentStock: 3,
            minStock: 1,
            active: false,
            categoryId: dairy.id!,
          ),
        );

        expect(await seedDevData(session, now: () => testNow), 24);

        final names = [for (final c in await Category.db.find(session)) c.name];
        expect(names, hasLength(9));
        expect(names, containsAll(['Lácteos y huevos', 'Snacks y dulces']));
        expect(names, isNot(contains('Lácteos')));
        final milk = (await Product.db.findFirstRow(
          session,
          where: (product) => product.sku.equals('LEC-400'),
        ))!;
        expect(milk.name, 'Leche evaporada (editada)');
        expect(milk.priceCents, 999);
        expect(milk.active, isFalse);
        expect(milk.categoryId, dairy.id);
      },
    );

    group('pedidos de ejemplo', () {
      late Session session;
      late TestClient client;

      setUp(() async {
        session = sessionBuilder.build();
        final alerts = StockAlerts(now: () => testNow);
        const sales = SalesReportProvider();
        final server = await serveRoutes(
          () => session,
          statsRoutes(
            overview: OverviewReportProvider(
              sales: sales,
              orderStatus: const OrderStatusReportProvider(),
              fulfillment: const FulfillmentReportProvider(),
              now: () => testNow,
            ),
            sales: sales,
            topProducts: const TopProductsReportProvider(),
            lowStock: LowStockReportProvider(alerts),
            expiring: ExpiringProductsReportProvider(alerts),
            guards: testGuards(google),
            now: () => testNow,
          ),
        );
        client = TestClient(server, google);
        addTearDown(server.close);
        await insertStaff(session, 'uid-staff');
        await seedDevData(session, now: () => testNow);
      });

      test('sin productos no crea pedidos', () async {
        final empty = sessionBuilder.build();
        await Promotion.db.deleteWhere(
          empty,
          where: (p) => Constant.bool(true),
        );
        await Product.db.deleteWhere(empty, where: (p) => Constant.bool(true));

        expect(await seedDevOrders(empty, now: () => testNow), 0);
        expect(await Order.db.count(empty), 0);
      });

      test(
        'reparte 40 pedidos en 30 días y dejan ventas para el panel',
        () async {
          expect(await seedDevOrders(session, now: () => testNow), 40);

          final orders = await Order.db.find(session);
          expect(orders, hasLength(40));
          expect(orders.map((o) => o.customerId).toSet(), hasLength(1));
          expect(
            orders.every(
              (o) =>
                  !o.createdAt.isAfter(testNow) &&
                  o.createdAt.isAfter(
                    testNow.subtract(const Duration(days: 31)),
                  ),
            ),
            isTrue,
          );
          // Todos los estados, y los dos más recientes esperan confirmación.
          expect(
            orders.map((o) => o.status).toSet(),
            OrderStatus.values.toSet(),
          );
          // El detalle del cobro, como un pedido de verdad: el subtotal a
          // precio normal y el descuento hasta el total.
          final items = await OrderItem.db.find(session);
          for (final order in orders) {
            final lines = items.where((item) => item.orderId == order.id);
            final subtotal = lines.fold(
              0,
              (sum, item) => sum + item.listUnitPriceCents * item.quantity,
            );
            expect(order.subtotalCents, subtotal, reason: '${order.number}');
            expect(order.subtotalCents, greaterThan(0));
            expect(order.discountCents, subtotal - order.totalCents);
            expect(
              order.totalCents,
              lines.fold(0, (sum, item) => sum + item.lineTotalCents),
            );
          }
          final newest = [...orders]
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          expect(
            newest.take(2).map((o) => o.status),
            everyElement(OrderStatus.pendingConfirmation),
          );

          final (status, sales) = await client.get(
            '/stats/sales',
            as: 'uid-staff',
          );
          expect(status, 200);
          final days = [
            for (final day in sales['daily'] as List)
              if (day['orders'] as int > 0) day['date'],
          ];
          expect(days.length, greaterThan(15));

          final (_, top) = await client.get(
            '/stats/top-products?limit=5',
            as: 'uid-staff',
          );
          expect(top['data'], hasLength(5));
        },
      );

      test('deja algo en las alertas de stock y de vencimiento', () async {
        await seedDevOrders(session, now: () => testNow);

        final (_, low) = await client.get('/stats/low-stock', as: 'uid-staff');
        expect(
          [for (final p in low['data'] as List) p['name']],
          containsAll(['Azúcar rubia 1 kg', 'Lejía 1 L']),
        );

        final (_, expiring) = await client.get(
          '/stats/expiring?days=7',
          as: 'uid-staff',
        );
        expect(
          [for (final p in expiring['data'] as List) p['name']],
          [
            'Yogurt de fresa 1 L',
          ],
        );
      });

      /// Un pedido de una cuenta real, con un item.
      Future<Order> otherCustomerOrder() async {
        final other = await insertUser(session, 'uid-cliente');
        final rice = (await Product.db.findFirstRow(
          session,
          where: (product) => product.sku.equals('ARR-5KG'),
        ))!;
        final order = await Order.db.insertRow(
          session,
          Order(
            status: OrderStatus.pendingConfirmation,
            totalCents: 2490,
            deliveryAddress: 'Jr. Real 1',
            customerId: other.id!,
          ),
        );
        await OrderItem.db.insertRow(
          session,
          OrderItem(
            quantity: 1,
            unitPriceCents: 2490,
            listUnitPriceCents: 2490,
            lineTotalCents: 2490,
            orderId: order.id!,
            productId: rice.id!,
          ),
        );
        return order;
      }

      /// Los del cliente de ejemplo, el más reciente primero.
      Future<List<Order>> demoOrders() async {
        final demo = (await User.db.findFirstRow(
          session,
          where: (user) => user.firebaseUid.equals('seed-cliente-demo'),
        ))!;
        final orders = await Order.db.find(
          session,
          where: (order) => order.customerId.equals(demo.id),
        );
        return orders..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }

      test('los pedidos de otra cuenta no impiden los de ejemplo', () async {
        await otherCustomerOrder();

        expect(await seedDevOrders(session, now: () => testNow), 40);
        expect(await Order.db.count(session), 41);
      });

      test('reiniciar: los de ejemplo, de nuevo hasta hoy; los demás, '
          'intactos', () async {
        await seedDevOrders(session, now: () => testNow);
        final other = await otherCustomerOrder();
        // La demo es 10 días después.
        final later = testNow.add(const Duration(days: 10));

        expect(await resetDevOrders(session, now: () => later), 40);

        final orders = await demoOrders();
        expect(orders, hasLength(40));
        expect(
          orders.every(
            (o) =>
                !o.createdAt.isAfter(later) &&
                o.createdAt.isAfter(later.subtract(const Duration(days: 31))),
          ),
          isTrue,
        );
        expect(
          orders.take(2).map((o) => o.status),
          everyElement(OrderStatus.pendingConfirmation),
        );
        // El pedido de la otra cuenta sigue, con su item; los items de los
        // pedidos de ejemplo viejos ya no están.
        expect(await Order.db.findById(session, other.id!), isNotNull);
        expect(
          await OrderItem.db.count(
            session,
            where: (item) => item.orderId.equals(other.id),
          ),
          1,
        );
        final demoItems = await OrderItem.db.count(
          session,
          where: (item) =>
              item.orderId.inSet({for (final order in orders) order.id!}),
        );
        expect(await OrderItem.db.count(session), demoItems + 1);

        // Los vencimientos de ejemplo, desde el día nuevo.
        final yogurt = (await Product.db.findFirstRow(
          session,
          where: (product) => product.sku.equals('YOG-1L'),
        ))!;
        expect(
          yogurt.expirationDate,
          utcMidnight(addDays(storeDay(later), 3)),
        );
      });

      test('reiniciar dos veces da lo mismo', () async {
        await resetDevOrders(session, now: () => testNow);
        final first = [for (final o in await demoOrders()) o.totalCents];

        await resetDevOrders(session, now: () => testNow);
        final second = [for (final o in await demoOrders()) o.totalCents];

        expect(second, first);
        expect(await Order.db.count(session), 40);
      });

      test('correrlo de nuevo no duplica los pedidos', () async {
        await seedDevOrders(session, now: () => testNow);

        expect(await seedDevOrders(session, now: () => testNow), 0);
        expect(await Order.db.count(session), 40);
        expect(
          await User.db.count(
            session,
            where: (user) => user.firebaseUid.equals('seed-cliente-demo'),
          ),
          1,
        );
      });
    });
  });
}
