import 'package:doulapp/core/widgets/doulapp_back.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Atrás vuelve a la ruta anterior real', (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/detail'),
              child: const Text('Abrir'),
            ),
          ),
        ),
        GoRoute(
          path: '/detail',
          builder: (_, _) => Scaffold(
            appBar: AppBar(
              leading: const DoulappBack(fallback: '/'),
              title: const Text('Detalle'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
  });
  testWidgets('Atrás usa destino explícito desde enlace directo', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/detail',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Inicio')),
        ),
        GoRoute(
          path: '/detail',
          builder: (_, _) => Scaffold(
            appBar: AppBar(
              leading: const DoulappBack(fallback: '/'),
              title: const Text('Detalle'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
  });
}
