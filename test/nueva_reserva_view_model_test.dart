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

  test('rejects past, non-hour, cross-day and short reservations', () {
    final repositories = AppRepositories.demo();
    final viewModel = NuevaReservaViewModel(
      espaciosRepository: repositories.espacios,
      usuario: repositories.usuarios.obtenerUsuarioDemo(),
      espacioInicialId: 'sala-001',
    );
    addTearDown(viewModel.dispose);

    viewModel.seleccionarDiaInicio(DateTime(2000, 1, 1));
    expect(viewModel.inicioPasado, isTrue);
    expect(viewModel.puedeConfirmar, isFalse);

    viewModel.seleccionarDiaInicio(DateTime.now().add(const Duration(days: 2)));
    viewModel.seleccionarHoraInicio(const TimeOfDay(hour: 10, minute: 30));
    expect(viewModel.horasEnPunto, isFalse);
    expect(viewModel.puedeConfirmar, isFalse);

    viewModel.seleccionarHoraInicio(const TimeOfDay(hour: 10, minute: 0));
    viewModel.seleccionarDiaFin(viewModel.inicio.add(const Duration(days: 1)));
    expect(viewModel.mismoDia, isFalse);
    expect(viewModel.puedeConfirmar, isFalse);

    viewModel.seleccionarDiaFin(viewModel.inicio);
    viewModel.seleccionarHoraFin(const TimeOfDay(hour: 10, minute: 30));
    expect(viewModel.duracionMinima, isFalse);
    expect(viewModel.puedeConfirmar, isFalse);
  });

  test('detects draft changes and restores the initial values', () {
    final repositories = AppRepositories.demo();
    final viewModel = NuevaReservaViewModel(
      espaciosRepository: repositories.espacios,
      usuario: repositories.usuarios.obtenerUsuarioDemo(),
      espacioInicialId: 'sala-001',
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.hayCambios, isFalse);

    viewModel.alternarExtra('agora-cafe');
    expect(viewModel.hayCambios, isTrue);

    viewModel.limpiar();
    expect(viewModel.hayCambios, isFalse);
    expect(viewModel.extrasSeleccionados, isEmpty);
  });
}
