import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/orders/admin_orders_providers.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/common/money.dart';
import 'package:neils/orders/order.dart';
import 'package:neils/orders/order_status.dart';
import 'package:neils/session/staff_permission.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// El envío acordado, del lado del personal: en la lista, en qué va; en el
/// detalle, la sugerencia, proponer, aceptar la contrapropuesta, el
/// historial, "Confirmar" esperando al envío y cancelar con motivo.
void main() {
  useBundledFonts();

  late FakeAdminOrdersRepository repository;

  DeliveryFeeOffer offer(
    String id,
    int cents, {
    bool fromCustomer = false,
    String? comment,
    DateTime? at,
  }) => DeliveryFeeOffer(
    id: id,
    fromCustomer: fromCustomer,
    amountCents: cents,
    comment: comment,
    createdAt: at ?? DateTime.utc(2026, 11, 20, 15),
  );

  setUp(() {
    repository = FakeAdminOrdersRepository([
      adminOrder(
        'o-1',
        OrderStatus.pendingConfirmation,
        customer: 'Ana Quispe',
        number: 1024,
        deliveryFeeStatus: DeliveryFeeStatus.toQuote,
        deliveryFeeEstimateCents: 620,
        deliveryDistanceKm: 3.2,
      ),
      adminOrder(
        'o-2',
        OrderStatus.pendingConfirmation,
        customer: 'Luis Rojas',
        number: 1023,
        deliveryFeeStatus: DeliveryFeeStatus.waitingCustomer,
        deliveryFeeCents: 620,
        deliveryFeeOffers: [
          offer(
            'of-1',
            620,
            at: DateTime.now().toUtc().subtract(const Duration(minutes: 25)),
          ),
        ],
      ),
      adminOrder(
        'o-3',
        OrderStatus.pendingConfirmation,
        customer: 'Rosa Díaz',
        number: 1022,
        deliveryFeeStatus: DeliveryFeeStatus.customerCountered,
        deliveryFeeCents: 620,
        deliveryFeeOffers: [
          offer('of-2', 620),
          offer('of-3', 500, fromCustomer: true, comment: 'vivo a 5 cuadras'),
        ],
      ),
      adminOrder(
        'o-4',
        OrderStatus.pendingConfirmation,
        customer: 'Pedro Ruiz',
        number: 1021,
        deliveryFeeStatus: DeliveryFeeStatus.accepted,
        deliveryFeeCents: 550,
        deliveryFeeOffers: [offer('of-4', 550)],
      ),
    ]);
  });

  Future<void> pumpOrders(
    WidgetTester tester, {
    double width = 1280,
    Set<StaffPermission>? permissions,
    ThemePreference appearance = ThemePreference.light,
  }) => pumpPanel(
    tester,
    at: '/admin/pedidos',
    width: width,
    permissions: permissions,
    overrides: [
      adminOrdersRepositoryProvider.overrideWithValue(repository),
      appearanceRepositoryProvider.overrideWithValue(
        MemoryAppearanceRepository(appearance),
      ),
    ],
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String text) =>
      tapAndSettle(tester, find.text(text).first);

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('la lista muestra en qué va el envío', (tester) async {
    await pumpOrders(tester);

    expect(find.text('Envío por calcular'), findsOneWidget);
    expect(find.text('Esperando al cliente hace 25 min'), findsOneWidget);
    expect(find.text('El cliente propone ${formatSoles(500)}'), findsOneWidget);
    expect(find.text('Envío ${formatSoles(550)}'), findsOneWidget);
  });

  testWidgets('propone el envío con la sugerencia', (tester) async {
    await pumpOrders(tester);
    await open(tester, 'Ana Quispe');

    expect(
      find.text('A 3.2 km · sugerido ${formatSoles(620)}'),
      findsOneWidget,
    );
    // El campo arranca con la sugerencia.
    expect(
      tester
          .widget<TextFormField>(field('Costo del envío (S/)'))
          .controller!
          .text,
      '6.20',
    );
    await tapAndSettle(tester, find.text('Enviar al cliente'));

    expect(repository.proposals, [('o-1', 620)]);
    expect(find.text('Tienda: ${formatSoles(620)}'), findsOneWidget);
  });

  testWidgets('el costo va de S/ 0 a S/ 200', (tester) async {
    await pumpOrders(tester);
    await open(tester, 'Ana Quispe');

    await tester.enterText(field('Costo del envío (S/)'), '250');
    await tapAndSettle(tester, find.text('Enviar al cliente'));

    expect(
      find.text(
        'Escribe un monto entre ${formatSoles(0)} y ${formatSoles(20000)}.',
      ),
      findsOneWidget,
    );
    expect(repository.proposals, isEmpty);
  });

  testWidgets('acepta la contrapropuesta', (tester) async {
    await pumpOrders(tester);
    await open(tester, 'Rosa Díaz');

    expect(
      find.text('Cliente: ${formatSoles(500)}, “vivo a 5 cuadras”'),
      findsOneWidget,
    );
    await tapAndSettle(
      tester,
      find.widgetWithText(FilledButton, 'Aceptar ${formatSoles(500)}'),
    );

    expect(repository.acceptedCounters, [('o-3', 'of-3')]);
    expect(find.text('Envío ${formatSoles(500)}'), findsWidgets);
    expect(find.text('Enviar al cliente'), findsNothing);
  });

  testWidgets('ante una contrapropuesta, también puede proponer otra', (
    tester,
  ) async {
    await pumpOrders(tester);
    await open(tester, 'Rosa Díaz');

    await tester.enterText(field('Costo del envío (S/)'), '5.50');
    await tapAndSettle(tester, find.text('Enviar al cliente'));

    expect(repository.proposals, [('o-3', 550)]);
  });

  testWidgets('Confirmar espera al envío aceptado', (tester) async {
    await pumpOrders(tester);
    await open(tester, 'Ana Quispe');

    final confirm = find.widgetWithText(FilledButton, 'Confirmar');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    expect(find.text('Falta que el cliente acepte el envío'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Cerrar'));
    await open(tester, 'Pedro Ruiz');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Confirmar'))
          .onPressed,
      isNotNull,
    );
    expect(find.text('Falta que el cliente acepte el envío'), findsNothing);
  });

  testWidgets('cancela con motivo', (tester) async {
    await pumpOrders(tester);
    await open(tester, 'Luis Rojas');

    await tapAndSettle(tester, find.text('Cancelar pedido'));
    final reason = field('Motivo (opcional)');
    await tester.enterText(reason, 'abc');
    final confirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, 'Cancelar pedido'),
    );
    await tapAndSettle(tester, confirm);
    expect(find.text('Escribe al menos 5 caracteres.'), findsOneWidget);
    expect(repository.changes, isEmpty);

    await tester.enterText(reason, 'El cliente no respondió');
    await tapAndSettle(tester, confirm);

    expect(repository.changes, [('o-2', OrderStatus.cancelled)]);
    expect(repository.cancelReasons, ['El cliente no respondió']);
  });

  testWidgets('sin orders.updateStatus, solo lo ve', (tester) async {
    await pumpOrders(
      tester,
      permissions: {StaffPermission.ordersView, StaffPermission.customersView},
    );
    await open(tester, 'Rosa Díaz');

    expect(
      find.text('Cliente: ${formatSoles(500)}, “vivo a 5 cuadras”'),
      findsOneWidget,
    );
    expect(field('Costo del envío (S/)'), findsNothing);
    expect(find.text('Enviar al cliente'), findsNothing);
    expect(find.textContaining('Aceptar'), findsNothing);
  });

  testWidgets('en oscuro y a 320 px', (tester) async {
    await pumpOrders(tester, width: 320, appearance: ThemePreference.dark);
    await open(tester, 'Rosa Díaz');

    expect(tester.takeException(), isNull);
    expect(find.text('Enviar al cliente'), findsOneWidget);
  });
}
