import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class ConfirmacionReservaViewModel extends ChangeNotifier {
  final Reserva reserva;
  final ReservasRepository reservasRepository;
  final SesionViewModel? sesionViewModel;
  late bool _confirmada;

  ConfirmacionReservaViewModel({
    required this.reserva,
    required this.reservasRepository,
    this.sesionViewModel,
  }) {
    _confirmada = reserva.estado == EstadoReserva.confirmada;
  }

  bool get confirmada => _confirmada;
  Reserva get reservaMostrada => _confirmada
      ? reserva.copyWith(estado: EstadoReserva.confirmada)
      : reserva;

  void confirmar() {
    if (_confirmada) return;
    final usuarioSesion = sesionViewModel?.usuarioActual;
    if (sesionViewModel != null && usuarioSesion == null) return;
    final reservaConfirmada = usuarioSesion == null
        ? reserva.copyWith(estado: EstadoReserva.confirmada)
        : reserva.copyWith(
            estado: EstadoReserva.confirmada,
            usuario: usuarioSesion,
          );
    reservasRepository.registrarReservaTemporal(reservaConfirmada);
    _confirmada = true;
    notifyListeners();
  }
}
