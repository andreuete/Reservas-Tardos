import 'package:flutter/foundation.dart';

import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class ConfirmacionReservaViewModel extends ChangeNotifier {
  final Reserva reserva;
  final ReservasRepository reservasRepository;
  final EspaciosRepository? espaciosRepository;
  final SesionViewModel? sesionViewModel;
  late bool _confirmada;
  String _error = '';

  ConfirmacionReservaViewModel({
    required this.reserva,
    required this.reservasRepository,
    this.espaciosRepository,
    this.sesionViewModel,
  }) {
    _confirmada = reserva.estado == EstadoReserva.confirmada;
  }

  bool get confirmada => _confirmada;
  String get error => _error;
  Reserva get reservaMostrada => _confirmada
      ? reserva.copyWith(estado: EstadoReserva.confirmada)
      : reserva;

  bool confirmar() {
    if (_confirmada) return true;
    final usuarioSesion = sesionViewModel?.usuarioActual;
    if (sesionViewModel != null && usuarioSesion == null) {
      _error = 'Debes iniciar sesión para confirmar la reserva.';
      notifyListeners();
      return false;
    }
    if (sesionViewModel != null &&
        (usuarioSesion == null || reserva.usuario.id != usuarioSesion.id)) {
      _error = 'La reserva no pertenece al usuario de la sesión.';
      notifyListeners();
      return false;
    }
    if (!_datosValidos) {
      _error = 'La reserva contiene datos inválidos.';
      notifyListeners();
      return false;
    }

    final reservaConfirmada = usuarioSesion == null
        ? reserva.copyWith(estado: EstadoReserva.confirmada)
        : reserva.copyWith(
            estado: EstadoReserva.confirmada,
            usuario: usuarioSesion,
          );
    try {
      reservasRepository.registrarReservaTemporal(reservaConfirmada);
      _error = '';
      _confirmada = true;
      notifyListeners();
      return true;
    } on StateError catch (_) {
      _error = 'La reserva ya está confirmada o no se puede guardar.';
      notifyListeners();
      return false;
    }
  }

  bool get _datosValidos {
    final ahora = DateTime.now();
    if (!reserva.fin.isAfter(reserva.inicio)) return false;
    if (reserva.inicio.isBefore(ahora)) return false;
    if (reserva.inicio.minute != 0 || reserva.fin.minute != 0) return false;
    if (reserva.inicio.year != reserva.fin.year ||
        reserva.inicio.month != reserva.fin.month ||
        reserva.inicio.day != reserva.fin.day) {
      return false;
    }
    if (reserva.duracion < const Duration(hours: 1)) return false;
    if (reserva.asistentes < 1 || reserva.asistentes > reserva.espacio.aforo) {
      return false;
    }
    if (!reserva.espacio.actividades.contains(reserva.actividad)) return false;
    if (reserva.tarifaHoraCentimos != reserva.espacio.precioHoraCentimos) {
      return false;
    }
    if (reserva.moneda != reserva.espacio.moneda) return false;

    final idsExtras = reserva.serviciosContratados
        .map((servicio) => servicio.servicioId)
        .toSet();
    if (idsExtras.length != reserva.serviciosContratados.length) return false;
    for (final contratado in reserva.serviciosContratados) {
      final ofrecido = reserva.espacio.serviciosDisponibles
          .where((servicio) => servicio.id == contratado.servicioId)
          .firstOrNull;
      if (ofrecido == null ||
          ofrecido.nombre != contratado.nombre ||
          ofrecido.precioCentimos != contratado.precioCentimos) {
        return false;
      }
    }

    final esperado =
        reserva.subtotalEspacioCentimos + reserva.subtotalServiciosCentimos;
    if (esperado != reserva.precioTotalCentimos) return false;

    final repository = espaciosRepository;
    if (repository != null &&
        repository.obtenerPorId(reserva.espacio.id)?.id != reserva.espacio.id) {
      return false;
    }

    return reserva.espacio.disponibilidad.any(
      (dia) =>
          dia.fecha.year == reserva.inicio.year &&
          dia.fecha.month == reserva.inicio.month &&
          dia.fecha.day == reserva.inicio.day &&
          dia.franjas.any(
            (franja) =>
                franja.disponible &&
                !reserva.inicio.isBefore(franja.inicio) &&
                !reserva.fin.isAfter(franja.fin),
          ),
    );
  }
}
