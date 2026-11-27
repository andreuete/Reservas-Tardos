import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/services/datos_demo.dart';
import 'package:reservas_tardo/ui/acceso/ui/login_screen.dart';
import 'package:reservas_tardo/ui/acceso/ui/register_screen.dart';
import 'package:reservas_tardo/ui/core/ui/main_navigation.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:reservas_tardo/ui/espacios/ui/espacios_screen.dart';
import 'package:reservas_tardo/ui/perfil/ui/perfil_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:reservas_tardo/ui/reservas/ui/nueva_reserva_screen.dart';

GoRouter createAppRouter({String initialLocation = '/login'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => Login(
          mostrarFlecha:
              state.uri.queryParameters['mostrarFlecha'] == 'true',
        ),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) => const Register(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigation(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explorar',
                builder: (context, state) => const EspaciosScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservar',
                builder: (context, state) => const NuevaReservaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mis-reservas',
                builder: (context, state) => const MisReservasScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/espacios/:id',
        redirect: (context, state) {
          final id = state.pathParameters['id'];
          final espacioExiste = DatosDemo.espacios.any(
            (espacio) => espacio.id == id,
          );
          return espacioExiste ? null : '/explorar';
        },
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final espacio = DatosDemo.espacios.firstWhere(
            (espacio) => espacio.id == id,
          );
          return EspacioDetalleScreen(espacio: espacio);
        },
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const UserProfile(),
      ),
    ],
  );
}
