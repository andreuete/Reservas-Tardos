import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/ui/reservas/view_models/nueva_reserva_view_model.dart';

void main() {
  test('uses availability and cent-based prices to build a reservation', () {
    final repositories = AppRepositories.demo();
    final viewModel = NuevaReservaViewModel(
      espaciosRepository: repositories.espacios,
      usuario: repositories.usuarios.obtenerUsuarioDemo(),
      espacioInicialId: 'sala-001',
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.puedeConfirmar, isTrue);
    expect(viewModel.subtotalEspacioCentimos, 1800);

    viewModel.alternarExtra('agora-cafe');
    expect(viewModel.precioTotalCentimos, 3000);

    viewModel.seleccionarHoraInicio(const TimeOfDay(hour: 14, minute: 0));
    expect(viewModel.disponibilidadValida, isFalse);
    expect(viewModel.puedeConfirmar, isFalse);
  });
}
