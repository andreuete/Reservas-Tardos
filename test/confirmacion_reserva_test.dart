import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';
import 'package:reservas_tardo/ui/reservas/view_models/confirmacion_reserva_view_model.dart';

void main() {
  test('confirms a reservation once in the in-memory repository', () {
    final repositories = AppRepositories.demo();
    final espacio = repositories.espacios.obtenerPorId('sala-001')!;
    final manana = DateTime.now().add(const Duration(days: 1));
    final inicio = DateTime(manana.year, manana.month, manana.day, 10);
    final fin = inicio.add(const Duration(hours: 1));
    final reserva = Reserva(
      id: 'reserva-temporal-test',
      espacio: espacio,
      usuario: repositories.usuarios.obtenerUsuarioDemo(),
      actividad: 'Reunión',
      inicio: inicio,
      fin: fin,
      asistentes: 2,
      estado: EstadoReserva.pendiente,
      tarifaHoraCentimos: espacio.precioHoraCentimos,
      moneda: espacio.moneda,
      serviciosContratados: const [],
    );
    final viewModel = ConfirmacionReservaViewModel(
      reserva: reserva,
      reservasRepository: repositories.reservas,
      espaciosRepository: repositories.espacios,
      sesionViewModel: repositories.sesion
        ..iniciarSesion(repositories.usuarios.obtenerUsuarioDemo()),
    );
    addTearDown(viewModel.dispose);

    viewModel.confirmar();
    viewModel.confirmar();

    final guardada = repositories.reservas.obtenerPorId(reserva.id);
    expect(viewModel.confirmada, isTrue);
    expect(guardada?.estado, EstadoReserva.confirmada);
    expect(
      repositories.reservas
          .obtenerPorUsuario(reserva.usuario.id)
          .where((elemento) => elemento.id == reserva.id)
          .length,
      1,
    );
  });

  test('rejects confirmation for invalid or foreign reservations', () {
    final repositories = AppRepositories.demo();
    final espacio = repositories.espacios.obtenerPorId('sala-001')!;
    final usuarioSesion = repositories.usuarios.obtenerUsuarioDemo();
    final usuarioAjeno = Usuario(
      id: 'usuario-ajeno',
      nombre: 'Usuario ajeno',
      correo: 'ajeno@ejemplo.com',
      contrasena: 'clave',
      imagenAsset: usuarioSesion.imagenAsset,
      eventosOrganizados: 0,
    );
    final manana = DateTime.now().add(const Duration(days: 1));
    final inicio = DateTime(manana.year, manana.month, manana.day, 10);
    final reserva = Reserva(
      id: 'reserva-ajena-test',
      espacio: espacio,
      usuario: usuarioAjeno,
      actividad: 'Reunión',
      inicio: inicio,
      fin: inicio.add(const Duration(hours: 2)),
      asistentes: 2,
      estado: EstadoReserva.pendiente,
      tarifaHoraCentimos: espacio.precioHoraCentimos,
      moneda: espacio.moneda,
      serviciosContratados: const [],
    );
    repositories.sesion.iniciarSesion(usuarioSesion);
    final viewModel = ConfirmacionReservaViewModel(
      reserva: reserva,
      reservasRepository: repositories.reservas,
      espaciosRepository: repositories.espacios,
      sesionViewModel: repositories.sesion,
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.confirmar(), isFalse);
    expect(viewModel.confirmada, isFalse);
    expect(viewModel.error, 'La reserva no pertenece al usuario de la sesión.');
  });
}
