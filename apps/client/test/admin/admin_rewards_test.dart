import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/admin/rewards/admin_rewards.dart';
import 'package:neils/admin/rewards/admin_rewards_providers.dart';
import 'package:neils/appearance/appearance.dart';
import 'package:neils/appearance/appearance_providers.dart';
import 'package:neils/appearance/appearance_repository.dart';
import 'package:neils/router/routes.dart';
import 'package:neils/session/staff_permission.dart';

import '../fakes.dart';
import '../support.dart';
import 'panel_support.dart';

/// La sección Recompensas del panel: el resumen, las reglas, los clientes
/// con sus ajustes y la configuración.
void main() {
  useBundledFonts();

  const purchase = AdminRewardRule(
    id: 'regla-1',
    name: '10 puntos por cada S/ 100',
    type: RewardRuleType.purchase,
    pointsPerStep: 10,
    stepCents: 10000,
  );

  const ana = AdminRewardCustomerDetail(
    userId: 'u-ana',
    name: 'Ana Quispe',
    email: 'ana@tienda.pe',
    balance: 30,
    referralCode: 'ANA23456',
    entries: [],
  );

  late FakeAdminRewardsRepository repository;

  setUp(() {
    repository = FakeAdminRewardsRepository(
      rules: [purchase],
      customers: [ana],
      monthSummary: (
        earned: 100,
        redeemed: 30,
        expired: 10,
        adjusted: 3,
        refunded: 0,
        availableVouchers: 0,
        topItems: const [],
      ),
    );
  });

  Future<void> pumpRewards(
    WidgetTester tester, {
    String at = Routes.adminRewards,
    Set<StaffPermission>? permissions,
    double width = 1280,
    ThemePreference appearance = ThemePreference.light,
  }) => pumpPanel(
    tester,
    at: at,
    width: width,
    permissions: permissions,
    overrides: [
      adminRewardsRepositoryProvider.overrideWithValue(repository),
      appearanceRepositoryProvider.overrideWithValue(
        MemoryAppearanceRepository(appearance),
      ),
    ],
  );

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('el resumen del mes', (tester) async {
    await pumpRewards(tester);

    for (final (label, value) in [
      ('Puntos dados', '100'),
      ('Canjeados', '30'),
      ('Vencidos', '10'),
      ('Ajustes del personal', '+3'),
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
      expect(find.text(value), findsOneWidget, reason: label);
    }
  });

  group('las reglas', () {
    testWidgets('lista cada regla con lo que da', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardRules);

      expect(find.text('10 puntos por cada S/ 100'), findsWidgets);
      expect(find.text('Compra'), findsOneWidget);
      expect(find.text('Activa'), findsOneWidget);
    });

    testWidgets('crea una regla de compra', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardRules);

      await tapAndSettle(tester, find.text('Nueva regla'));
      await tester.enterText(field('Nombre'), '5 puntos por cada S/ 50');
      await tester.enterText(field('Puntos'), '5');
      await tester.enterText(field('Por cada (S/)'), '50');
      await tester.enterText(field('Compra mínima (S/, opcional)'), '20');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      final saved = repository.savedRules.single;
      expect(saved.type, RewardRuleType.purchase);
      expect(saved.name, '5 puntos por cada S/ 50');
      expect(
        (saved.pointsPerStep, saved.stepCents, saved.minPurchaseCents),
        (5, 5000, 2000),
      );
      expect(find.text('5 puntos por cada S/ 50'), findsWidgets);
    });

    testWidgets('el formulario cambia sus campos con el tipo', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardRules);
      await tapAndSettle(tester, find.text('Nueva regla'));

      await tapAndSettle(tester, find.text('Compra').last);
      await tapAndSettle(tester, find.text('Hito de la cuenta').last);

      expect(field('Por cada (S/)'), findsNothing);
      expect(field('Puntos'), findsOneWidget);
      expect(find.text('Hito'), findsOneWidget);

      await tapAndSettle(tester, find.text('Hito de la cuenta').last);
      await tapAndSettle(tester, find.text('Referidos').last);
      expect(field('Puntos para quien invita'), findsOneWidget);
      expect(field('Puntos para el invitado'), findsOneWidget);
    });

    testWidgets('los datos que faltan se piden antes de guardar', (
      tester,
    ) async {
      await pumpRewards(tester, at: Routes.adminRewardRules);
      await tapAndSettle(tester, find.text('Nueva regla'));

      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Crear'));

      expect(find.text('Escribe el nombre.'), findsOneWidget);
      expect(find.text('Escribe un número entero.'), findsWidgets);
      expect(repository.savedRules, isEmpty);
    });

    testWidgets('apagar una regla', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardRules);

      await tapAndSettle(tester, find.text('10 puntos por cada S/ 100').first);
      await tapAndSettle(tester, find.widgetWithText(SwitchListTile, 'Activa'));
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

      expect(repository.savedRules.single.active, isFalse);
      expect(find.text('Apagada'), findsOneWidget);
    });
  });

  group('los clientes', () {
    testWidgets('dar y quitar puntos pide motivo', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardCustomers);

      await tapAndSettle(tester, find.text('Ana Quispe'));
      expect(find.text('ANA23456'), findsOneWidget);
      await tapAndSettle(tester, find.text('Dar o quitar puntos'));

      await tester.enterText(field('Puntos (negativos para quitar)'), '50');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));
      expect(
        find.text('Escribe el motivo (al menos 5 caracteres).'),
        findsOneWidget,
      );

      await tester.enterText(field('Motivo'), 'Reseña en Google');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

      expect(repository.adjustments, [('u-ana', 50, 'Reseña en Google')]);
      expect(find.text('Reseña en Google'), findsOneWidget);
    });

    testWidgets('quitar más de lo que tiene muestra el aviso', (tester) async {
      await pumpRewards(tester, at: Routes.adminRewardCustomers);
      await tapAndSettle(tester, find.text('Ana Quispe'));
      await tapAndSettle(tester, find.text('Dar o quitar puntos'));

      await tester.enterText(field('Puntos (negativos para quitar)'), '-100');
      await tester.enterText(field('Motivo'), 'Corrección');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));

      expect(find.text('El saldo no puede quedar negativo'), findsOneWidget);
      expect(repository.adjustments, isEmpty);
    });
  });

  testWidgets('la configuración guarda los meses o nunca', (tester) async {
    await pumpRewards(tester, at: Routes.adminRewardSettings);

    await tester.enterText(field('Meses sin actividad'), '6');
    await tester.enterText(field('Multiplicador VIP (%)'), '150');
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));
    expect(repository.savedSettings.last.inactivityMonths, 6);
    expect(repository.savedSettings.last.vipMultiplierPercent, 150);

    await tapAndSettle(
      tester,
      find.widgetWithText(CheckboxListTile, 'Los puntos no vencen'),
    );
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Guardar'));
    expect(repository.savedSettings.last.inactivityMonths, isNull);
  });

  testWidgets('sin rewards.manage se ve pero no se cambia', (tester) async {
    await pumpRewards(
      tester,
      at: Routes.adminRewardRules,
      permissions: {StaffPermission.rewardsView},
    );
    expect(find.text('Nueva regla'), findsNothing);

    await tapAndSettle(tester, find.text('Clientes'));
    await tapAndSettle(tester, find.text('Ana Quispe'));
    expect(find.text('Dar o quitar puntos'), findsNothing);
  });

  testWidgets('sin permisos de recompensas no aparece en el menú', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      at: Routes.admin,
      permissions: {StaffPermission.statsView},
    );

    expect(find.text('Recompensas'), findsNothing);
  });

  testWidgets('en oscuro y a 320 px', (tester) async {
    await pumpRewards(
      tester,
      at: Routes.adminRewardRules,
      width: 320,
      appearance: ThemePreference.dark,
    );
    expect(tester.takeException(), isNull);

    await tapAndSettle(tester, find.text('Nueva regla'));
    expect(tester.takeException(), isNull);
  });
}
