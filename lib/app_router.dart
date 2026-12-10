import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';
import 'package:reservas_tardo/ui/acceso/ui/login_screen.dart';
import 'package:reservas_tardo/ui/acceso/ui/register_screen.dart';
import 'package:reservas_tardo/ui/core/ui/main_navigation.dart';
import 'package:reservas_tardo/ui/core/ui/ruta_no_encontrada_screen.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacios_screen.dart';
import 'package:reservas_tardo/ui/perfil/ui/perfil_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/confirmacion_reserva_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/nueva_reserva_screen.dart';

GoRouter createAppRouter({
  String initialLocation = '/login',
  AppRepositories? repositories,
}) {
  final appRepositories = repositories ?? AppRepositories.demo();
  final SesionViewModel sesion = appRepositories.sesion;
  const rutasPublicas = {'/login', '/registro', '/explorar'};
  final rutaEspacioPublica = RegExp(r'^/espacios/[^/]+$');

  String? redirigir(String? destino) {
    if (destino == null) return null;
    final uri = Uri.parse(destino);
    final ruta = uri.path;
    final esRutaPublica =
        rutasPublicas.contains(ruta) || rutaEspacioPublica.hasMatch(ruta);
    final esRutaPrivada =
        ruta == '/reservar' ||
        ruta == '/mis-reservas' ||
        ruta == '/perfil' ||
        ruta == '/confirmacion' ||
        ruta.startsWith('/reservas/') ||
        RegExp(r'^/espacios/[^/]+/reservar(?:/revision)?$').hasMatch(ruta);

    if ((ruta == '/login' || ruta == '/registro') && sesion.haySesion) {
      final pendiente = sesion.destinoPendiente;
      if (pendiente != null) return pendiente;
      return '/explorar';
    }

    if (esRutaPublica) return null;
    if (!esRutaPrivada) return null;

    if (!sesion.haySesion) {
      sesion.guardarDestinoPendiente(destino);
      return '/login';
    }
    return null;
  }

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: sesion,
    redirect: (context, state) => redirigir(state.uri.toString()),
    errorBuilder: (context, state) => const RutaNoEncontradaScreen(),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => Login(
          usuariosRepository: appRepositories.usuarios,
          sesionViewModel: sesion,
          mostrarFlecha: state.uri.queryParameters['mostrarFlecha'] == 'true',
          nombreInicial: state.uri.queryParameters['nombre'],
          correoRegistro: state.uri.queryParameters['correo'],
          contrasenaRegistro: state.uri.queryParameters['contrasena'],
          cuentaCreada: state.uri.queryParameters['registro'] == 'ok',
        ),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) =>
            Register(usuariosRepository: appRepositories.usuarios),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainNavigation(
          navigationShell: navigationShell,
          sesionViewModel: sesion,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explorar',
                builder: (context, state) => EspaciosScreen(
                  espaciosRepository: appRepositories.espacios,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservar',
                builder: (context, state) => NuevaReservaScreen(
                  espaciosRepository: appRepositories.espacios,
                  usuariosRepository: appRepositories.usuarios,
                  sesionViewModel: sesion,
                  espacioInicialId: state.uri.queryParameters['espacioId'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mis-reservas',
                builder: (context, state) => MisReservasScreen(
                  repositories: appRepositories,
                  sesionViewModel: sesion,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/espacios/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          if (appRepositories.espacios.obtenerPorId(id) == null) {
            return const EspacioNoEncontradoScreen();
          }
          return EspacioDetalleScreen(
            espacioId: id,
            espaciosRepository: appRepositories.espacios,
            usuariosRepository: appRepositories.usuarios,
          );
        },
      ),
      GoRoute(
        path: '/espacios/:id/reservar',
        builder: (context, state) => NuevaReservaScreen(
          espaciosRepository: appRepositories.espacios,
          usuariosRepository: appRepositories.usuarios,
          sesionViewModel: sesion,
          espacioInicialId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/espacios/:id/reservar/revision',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          if (appRepositories.espacios.obtenerPorId(id) == null) {
            return const EspacioNoEncontradoScreen();
          }
          if (state.extra is! Reserva) {
            return const ReservaNoDisponibleScreen();
          }
          final reserva = state.extra as Reserva;
          if (reserva.espacio.id != id ||
              reserva.usuario.id != sesion.usuarioActual?.id) {
            return const ReservaNoDisponibleScreen();
          }
          return ConfirmacionReservaScreen(
            reserva: reserva,
            reservasRepository: appRepositories.reservas,
            espaciosRepository: appRepositories.espacios,
            sesionViewModel: sesion,
          );
        },
      ),
      GoRoute(
        path: '/reservas/:id',
        builder: (context, state) {
          final reservaId = state.pathParameters['id']!;
          final reserva = appRepositories.reservas.obtenerPorId(reservaId);
          final usuario = sesion.usuarioActual;
          if (reserva == null ||
              usuario == null ||
              reserva.usuario.id != usuario.id) {
            return const ReservaNoDisponibleScreen();
          }
          return ConfirmacionReservaScreen(
            reserva: reserva,
            reservasRepository: appRepositories.reservas,
            espaciosRepository: appRepositories.espacios,
            sesionViewModel: sesion,
          );
        },
      ),
      GoRoute(
        path: '/confirmacion',
        redirect: (context, state) =>
            state.extra is Reserva ? null : '/explorar',
        builder: (context, state) => ConfirmacionReservaScreen(
          reserva: state.extra as Reserva,
          reservasRepository: appRepositories.reservas,
          espaciosRepository: appRepositories.espacios,
          sesionViewModel: sesion,
        ),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) =>
            UserProfile(repositories: appRepositories, sesionViewModel: sesion),
      ),
    ],
  );
}
