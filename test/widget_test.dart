import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/app_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/data/services/datos_demo.dart';
import 'package:reservas_tardo/ui/acceso/ui/login_screen.dart';
import 'package:reservas_tardo/ui/core/ui/formato_precio.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:reservas_tardo/ui/perfil/ui/perfil_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/mis_reservas_screen.dart';

void main() {
  test(
    'session starts, exposes the user and closes while clearing pending route',
    () {
      final repositories = AppRepositories.demo();
      final sesion = repositories.sesion;
      final usuario = repositories.usuarios.obtenerUsuarioDemo();

      sesion.guardarDestinoPendiente('/mis-reservas');
      sesion.marcarBorradorActivo();
      sesion.iniciarSesion(usuario);

      expect(sesion.haySesion, isTrue);
      expect(sesion.consultarSesion()?.id, usuario.id);
      expect(sesion.hayBorradorActivo, isTrue);

      sesion.cerrarSesion();

      expect(sesion.haySesion, isFalse);
      expect(sesion.usuarioActual, isNull);
      expect(sesion.destinoPendiente, isNull);
      expect(sesion.hayBorradorActivo, isFalse);
    },
  );

  testWidgets('logout asks for confirmation and blocks private routes', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    repositories.sesion.iniciarSesion(
      repositories.usuarios.obtenerUsuarioDemo(),
    );
    repositories.sesion.marcarBorradorActivo();
    final router = createAppRouter(
      initialLocation: '/perfil',
      repositories: repositories,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Cerrar sesión'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Se cerrará tu sesión y se eliminará el borrador de reserva activo.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cerrar sesión'), findsWidgets);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repositories.sesion.haySesion, isTrue);
    expect(repositories.sesion.hayBorradorActivo, isTrue);

    await tester.tap(find.text('Cerrar sesión').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Cerrar sesión'),
      ),
    );
    await tester.pumpAndSettle();

    expect(repositories.sesion.haySesion, isFalse);
    expect(repositories.sesion.hayBorradorActivo, isFalse);
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });

  testWidgets('login identifies the demo user by name', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();

    await tester.pumpWidget(
      MaterialApp(
        home: Login(
          usuariosRepository: repositories.usuarios,
          sesionViewModel: repositories.sesion,
        ),
      ),
    );

    expect(find.text('Nombre de usuario'), findsOneWidget);
    expect(find.textContaining(DatosDemo.usuario.nombre), findsWidgets);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(
      tester
          .widgetList<EditableText>(find.byType(EditableText))
          .last
          .obscureText,
      isTrue,
    );
  });

  testWidgets('private reservation route preserves the destination for login', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    final router = createAppRouter(
      initialLocation: '/reservar?espacioId=sala-001',
      repositories: repositories,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(
      repositories.sesion.destinoPendiente,
      '/reservar?espacioId=sala-001',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      DatosDemo.usuario.contrasena,
    );
    await tester.scrollUntilVisible(
      find.text('ENTRAR'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/reservar');
  });

  test('the demo user is valid and is shared by the repositories', () {
    final repositories = AppRepositories.demo();
    final usuario = repositories.usuarios.obtenerUsuarioDemo();

    expect(usuario.id, 'usuario-1');
    expect(usuario.nombre, DatosDemo.usuario.nombre);
    expect(usuario.correo, DatosDemo.usuario.correo);
    expect(usuario.contrasena, DatosDemo.usuario.contrasena);
    expect(usuario.nombre.trim(), isNotEmpty);
    expect(usuario.correo.trim(), isNotEmpty);
  });

  test('registration trims values and rejects duplicate emails', () {
    final repositories = AppRepositories.demo();
    final usuario = repositories.usuarios.registrarUsuario(
      nombre: '  Nueva cuenta  ',
      correo: '  nuevo@ejemplo.com  ',
      contrasena: 'clave',
    );

    expect(usuario?.nombre, 'Nueva cuenta');
    expect(usuario?.correo, 'nuevo@ejemplo.com');
    expect(usuario?.contrasena, 'clave');
    expect(
      repositories.usuarios.registrarUsuario(
        nombre: '  NUEVA CUENTA  ',
        correo: 'NUEVO@EJEMPLO.COM',
        contrasena: 'otra-clave',
      ),
      isNull,
    );
    expect(repositories.usuarios.obtenerTodos(), hasLength(2));
  });

  testWidgets(
    'registration returns to login and preserves pending destination',
    (WidgetTester tester) async {
      final repositories = AppRepositories.demo();
      repositories.sesion.guardarDestinoPendiente('/mis-reservas');
      final router = createAppRouter(
        initialLocation: '/registro',
        repositories: repositories,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final camposRegistro = find.byType(TextFormField);
      await tester.ensureVisible(find.text('REGISTRAR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REGISTRAR'));
      await tester.pumpAndSettle();
      expect(
        find.text('El nombre de usuario no puede estar vacío.'),
        findsOneWidget,
      );
      expect(
        find.text('El correo electrónico no puede estar vacío.'),
        findsOneWidget,
      );
      expect(find.text('La contraseña no puede estar vacía.'), findsOneWidget);
      expect(find.text('Confirma la contraseña.'), findsOneWidget);
      expect(find.text('Debes aceptar las condiciones.'), findsOneWidget);

      await tester.enterText(camposRegistro.at(0), '  Nueva cuenta  ');
      await tester.enterText(camposRegistro.at(1), 'nuevo@ejemplo.com');
      await tester.enterText(camposRegistro.at(2), 'clave-nueva');
      await tester.enterText(camposRegistro.at(3), 'clave-distinta');
      await tester.scrollUntilVisible(
        find.byType(CheckboxListTile),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.tap(find.text('REGISTRAR'));
      await tester.pumpAndSettle();
      expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);

      await tester.enterText(camposRegistro.at(0), DatosDemo.usuario.nombre);
      await tester.enterText(camposRegistro.at(1), DatosDemo.usuario.correo);
      await tester.enterText(camposRegistro.at(3), 'clave-nueva');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.text('REGISTRAR'));
      await tester.pumpAndSettle();

      expect(find.text('Este correo ya está registrado'), findsOneWidget);
      expect(repositories.usuarios.obtenerTodos(), hasLength(1));

      await tester.enterText(camposRegistro.at(0), '  Nueva cuenta  ');
      await tester.enterText(camposRegistro.at(1), '  nuevo@ejemplo.com  ');
      await tester.enterText(camposRegistro.at(3), 'clave-nueva');
      await tester.ensureVisible(find.text('REGISTRAR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REGISTRAR'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/login');
      expect(
        find.text('Cuenta creada. Ya puedes iniciar sesión'),
        findsOneWidget,
      );
      expect(find.text('Correo registrado: nuevo@ejemplo.com'), findsOneWidget);
      expect(find.text('Contraseña registrada'), findsOneWidget);
      expect(repositories.sesion.haySesion, isFalse);
      expect(repositories.sesion.destinoPendiente, '/mis-reservas');

      final camposLogin = find.byType(TextFormField);
      expect(
        tester.widget<TextFormField>(camposLogin.at(0)).controller?.text,
        'Nueva cuenta',
      );
      expect(
        tester.widget<TextFormField>(camposLogin.at(1)).controller?.text,
        'clave-nueva',
      );
      await tester.enterText(camposLogin.at(1), 'clave-nueva');
      tester.testTextInput.hide();
      await tester.scrollUntilVisible(
        find.text('ENTRAR'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('ENTRAR'));
      await tester.tap(find.text('ENTRAR'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/mis-reservas');
      expect(repositories.sesion.usuarioActual?.nombre, 'Nueva cuenta');
      expect(repositories.sesion.destinoPendiente, isNull);
    },
  );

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
      const Color(0xFF202720),
    );
    expect(
      tester.widget<Text>(find.text('Light title')).style?.color,
      Colors.white,
    );
    expect(
      tester.widget<Text>(find.text('Light description')).style?.color,
      const Color(0xFFE2E9E2),
    );
  });

  testWidgets('catalog and detail fit a narrow mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repositories = AppRepositories.demo();
    final espacio = repositories.espacios.obtenerTodos().first;
    final router = createAppRouter(
      initialLocation: '/explorar',
      repositories: repositories,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(espacio.nombre), 250);
    expect(tester.takeException(), isNull);

    router.go('/espacios/${espacio.id}');
    await tester.pumpAndSettle();
    expect(find.text('Reservar este espacio'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
                imagen: DatosDemo.usuario.imagenAsset,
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
    final repositories = AppRepositories.demo();
    final espacios = repositories.espacios.obtenerTodos();
    final router = createAppRouter(
      initialLocation: '/explorar',
      repositories: repositories,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.scrollUntilVisible(find.text(espacios[0].nombre), 300);
    expect(find.text(espacios[0].nombre), findsOneWidget);

    await tester.scrollUntilVisible(find.text(espacios[1].nombre), 500);
    expect(find.text(espacios[1].nombre), findsOneWidget);

    router.go('/espacios/${espacios[1].id}');
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      '/espacios/sala-002',
    );
    expect(find.byType(EspacioDetalleScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(espacios[1].descripcion),
      300,
      scrollable: find
          .descendant(
            of: find.byType(EspacioDetalleScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text(espacios[1].descripcion), findsOneWidget);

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
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('lists the remaining spaces from the domain model', (
    WidgetTester tester,
  ) async {
    final espacios = AppRepositories.demo().espacios.obtenerTodos();
    final router = createAppRouter(initialLocation: '/explorar');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.scrollUntilVisible(find.text(espacios.last.nombre), 500);

    expect(find.text(espacios.last.nombre), findsOneWidget);
  });

  testWidgets('shows reservation prices from repository domain models', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    await tester.pumpWidget(
      MaterialApp(home: MisReservasScreen(repositories: repositories)),
    );

    final reserva = repositories.reservas.obtenerTodas().first;
    expect(find.text('Total:'), findsWidgets);
    expect(
      find.text(formatearPrecio(reserva.precioTotalCentimos, reserva.moneda)),
      findsOneWidget,
    );
  });

  testWidgets('shows the canonical reservation route directly', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    final router = createAppRouter(
      initialLocation: '/espacios/sala-001/reservar',
      repositories: repositories,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(repositories.sesion.destinoPendiente, '/espacios/sala-001/reservar');
  });

  testWidgets('shows missing space and unknown route screens', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();

    final missingSpaceRouter = createAppRouter(
      initialLocation: '/espacios/no-existe',
      repositories: repositories,
    );
    addTearDown(missingSpaceRouter.dispose);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: missingSpaceRouter),
    );
    await tester.pumpAndSettle();
    expect(find.text('Espacio no encontrado'), findsWidgets);

    final unknownRouter = createAppRouter(
      initialLocation: '/ruta/desconocida',
      repositories: AppRepositories.demo(),
    );
    addTearDown(unknownRouter.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: unknownRouter));
    await tester.pumpAndSettle();
    expect(find.text('Página no encontrada'), findsOneWidget);
  });

  testWidgets('shows unavailable reservation for wrong or missing id', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    repositories.sesion.iniciarSesionDemostracion();
    final router = createAppRouter(
      initialLocation: '/reservas/reserva-inexistente',
      repositories: repositories,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Reserva no disponible'), findsWidgets);
  });

  testWidgets(
    'login rejects incorrect data and preserves pending destination',
    (WidgetTester tester) async {
      final repositories = AppRepositories.demo();
      repositories.sesion.guardarDestinoPendiente('/mis-reservas');
      await tester.pumpWidget(
        MaterialApp(
          home: Login(
            usuariosRepository: repositories.usuarios,
            sesionViewModel: repositories.sesion,
          ),
        ),
      );

      final campos = find.byType(TextFormField);
      await tester.enterText(campos.at(0), DatosDemo.usuario.nombre);
      await tester.enterText(campos.at(1), 'incorrecta');
      await tester.scrollUntilVisible(
        find.text('ENTRAR'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ENTRAR'));
      await tester.pumpAndSettle();

      expect(find.text('Los datos de acceso no son correctos'), findsOneWidget);
      expect(repositories.sesion.haySesion, isFalse);
      expect(repositories.sesion.destinoPendiente, '/mis-reservas');
      expect(
        tester.widget<TextFormField>(campos.at(0)).controller?.text,
        DatosDemo.usuario.nombre,
      );
    },
  );

  testWidgets('login offers the required auxiliary actions', (
    WidgetTester tester,
  ) async {
    final repositories = AppRepositories.demo();
    await tester.pumpWidget(
      MaterialApp(
        home: Login(
          usuariosRepository: repositories.usuarios,
          sesionViewModel: repositories.sesion,
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Limpiar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Limpiar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Crear cuenta'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Crear cuenta'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Explorar espacios'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Explorar espacios'), findsOneWidget);
  });
}
