import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/acceso/ui/login_screen.dart';
import 'package:reservas_tardo/ui/acceso/ui/register_screen.dart';
import 'package:reservas_tardo/ui/core/ui/main_navigation.dart';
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

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => Login(
          usuariosRepository: appRepositories.usuarios,
          mostrarFlecha: state.uri.queryParameters['mostrarFlecha'] == 'true',
        ),
      ),
      GoRoute(path: '/registro', builder: (context, state) => const Register()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigation(navigationShell: navigationShell),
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
                  espacioInicialId: state.uri.queryParameters['espacioId'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mis-reservas',
                builder: (context, state) =>
                    MisReservasScreen(repositories: appRepositories),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/espacios/:id',
        redirect: (context, state) {
          final id = state.pathParameters['id'];
          return id != null && appRepositories.espacios.obtenerPorId(id) != null
              ? null
              : '/explorar';
        },
        builder: (context, state) => EspacioDetalleScreen(
          espacioId: state.pathParameters['id']!,
          espaciosRepository: appRepositories.espacios,
          usuariosRepository: appRepositories.usuarios,
        ),
      ),
      GoRoute(
        path: '/confirmacion',
        redirect: (context, state) =>
            state.extra is Reserva ? null : '/explorar',
        builder: (context, state) => ConfirmacionReservaScreen(
          reserva: state.extra as Reserva,
          reservasRepository: appRepositories.reservas,
        ),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => UserProfile(repositories: appRepositories),
      ),
    ],
  );
}
