import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/app_router.dart';
import 'package:reservas_tardo/data/services/datos_demo.dart';
import 'package:reservas_tardo/ui/components/generic/texto_app.dart';
import 'package:reservas_tardo/ui/perfil/ui/perfil_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/mis_reservas_screen.dart';

void main() {
  testWidgets('supports dark and light text with the shared component', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            TextoApp(texto: 'Dark title', tipo: TipoTexto.titulo),
            TextoApp(texto: 'Light title', tipo: TipoTexto.titulo, claro: true),
            TextoApp(
              texto: 'Light description',
              tipo: TipoTexto.descripcion,
              claro: true,
            ),
          ],
        ),
      ),
    );

    expect(
      tester.widget<Text>(find.text('Dark title')).style?.color,
      const Color(0xFF120B0B),
    );
    expect(
      tester.widget<Text>(find.text('Light title')).style?.color,
      Colors.white,
    );
    expect(
      tester.widget<Text>(find.text('Light description')).style?.color,
      const Color(0xFFD3D1D1),
    );
  });

  testWidgets('fits the profile username on a narrow screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: ProfileHeader(
                nombre: DatosDemo.usuario.nombre,
                imagen: DatosDemo.usuario.imagen,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text(DatosDemo.usuario.nombre), findsOneWidget);
    expect(find.byType(FittedBox), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows spaces and their domain details', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter(initialLocation: '/explorar');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    expect(find.text(DatosDemo.espacios[0].nombre), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(DatosDemo.espacios[1].nombre),
      500,
    );
    expect(find.text(DatosDemo.espacios[1].nombre), findsOneWidget);

    await tester.tap(find.text(DatosDemo.espacios[1].nombre));
    await tester.pumpAndSettle();

    expect(find.text(DatosDemo.espacios[1].descripcion), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/explorar');
  });

  testWidgets('back button on a root tab navigates to its fallback route', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter(initialLocation: '/reservar');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/explorar');
  });

  testWidgets('lists the remaining spaces from the domain model', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter(initialLocation: '/explorar');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.scrollUntilVisible(
      find.text(DatosDemo.espacios.last.nombre),
      500,
    );

    expect(find.text(DatosDemo.espacios.last.nombre), findsOneWidget);
  });

  testWidgets('shows reservation dates and prices from reservation models', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MisReservasScreen()));

    expect(find.text('21 NOV 21:00 - 22:00'), findsOneWidget);
    expect(find.text('300 €'), findsOneWidget);
  });
}
