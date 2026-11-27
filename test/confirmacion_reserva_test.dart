import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/reservas/view_models/confirmacion_reserva_view_model.dart';

void main() {
  test('confirms a reservation once in the in-memory repository', () {
    final repositories = AppRepositories.demo();
    final espacio = repositories.espacios.obtenerPorId('sala-001')!;
    final reserva = Reserva(
      id: 'reserva-temporal-test',
      espacio: espacio,
      usuario: repositories.usuarios.obtenerUsuarioDemo(),
      actividad: 'Reunión',
      inicio: DateTime(2030, 1, 2, 10),
      fin: DateTime(2030, 1, 2, 12),
      asistentes: 2,
      estado: EstadoReserva.pendiente,
      tarifaHoraCentimos: espacio.precioHoraCentimos,
      moneda: espacio.moneda,
      serviciosContratados: const [],
    );
    final viewModel = ConfirmacionReservaViewModel(
      reserva: reserva,
      reservasRepository: repositories.reservas,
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
}
