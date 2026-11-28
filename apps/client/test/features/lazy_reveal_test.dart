import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neils/features/shared/lazy_reveal.dart';

/// LazyReveal: lo de más abajo se construye recién al acercarse.
void main() {
  testWidgets('LazyReveal construye al acercarse y no antes', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var builds = 0;
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          // Como la portada: una columna que se desplaza, todo construido.
          body: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                const SizedBox(height: 2000),
                LazyReveal(
                  placeholderHeight: 300,
                  builder: (_) {
                    builds++;
                    return const SizedBox(
                      height: 500,
                      child: Text('Construido'),
                    );
                  },
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Arriba en 2000: más lejos que 800 + 600.
    expect(builds, 0);
    expect(find.text('Construido', skipOffstage: false), findsNothing);

    controller.jumpTo(500);
    await tester.pumpAndSettle();
    expect(builds, 0, reason: 'a 1500 todavía está lejos');

    controller.jumpTo(700);
    await tester.pumpAndSettle();
    expect(builds, 1, reason: 'a 1300: entra en el margen');
    expect(find.text('Construido', skipOffstage: false), findsOneWidget);

    // No vuelve atrás.
    controller.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Construido', skipOffstage: false), findsOneWidget);
  });

  testWidgets('lo que ya se ve se construye enseguida', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [LazyReveal(builder: (_) => const Text('Arriba'))],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arriba'), findsOneWidget);
  });

  testWidgets('mientras no se construye, ocupa su lugar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 3000),
                LazyReveal(
                  placeholderHeight: 320,
                  builder: (_) => const Text('Abajo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(LazyReveal, skipOffstage: false)).height,
      320,
    );
  });
}
