import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/app_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/nueva_reserva_screen.dart';

void main() {
  testWidgets('completes a space-to-confirmation reservation flow', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    final reservasIniciales = repositories.reservas
        .obtenerPorUsuario('usuario-1')
        .length;
    final router = createAppRouter(
      initialLocation: '/espacios/sala-001',
      repositories: repositories,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Reservar este espacio'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(EspacioDetalleScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Reservar este espacio'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Reservar este espacio'),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.text('Iniciar sesión'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ENTRAR'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Revisar y confirmar'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(NuevaReservaScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Revisar y confirmar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revisar y confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('Revisa los datos antes de confirmar'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar reserva'));
    await tester.pumpAndSettle();

    expect(find.text('¡Reserva confirmada!'), findsOneWidget);
    expect(
      repositories.reservas.obtenerPorUsuario('usuario-1').length,
      reservasIniciales + 1,
    );

    await tester.tap(find.text('Ver mis reservas'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/mis-reservas');
    expect(find.text('Sala Ágora'), findsWidgets);
  });
}
