import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';

class ConfirmacionReservaViewModel extends ChangeNotifier {
  final Reserva reserva;
  final ReservasRepository reservasRepository;
  bool _confirmada = false;

  ConfirmacionReservaViewModel({
    required this.reserva,
    required this.reservasRepository,
  });

  bool get confirmada => _confirmada;
  Reserva get reservaMostrada => _confirmada
      ? reserva.copyWith(estado: EstadoReserva.confirmada)
      : reserva;

  void confirmar() {
    if (_confirmada) return;
    reservasRepository.registrarReservaTemporal(
      reserva.copyWith(estado: EstadoReserva.confirmada),
    );
    _confirmada = true;
    notifyListeners();
  }
}
