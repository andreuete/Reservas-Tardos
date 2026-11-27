import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/models/reserva_dto.dart';
import 'package:reservas_tardo/data/services/datos_simulados_service.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/domain/models/servicio_contratado.dart';

class ReservasRepository extends ChangeNotifier {
  final List<Reserva> _reservas;

  ReservasRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
  }) : _reservas = List<Reserva>.of(
         service.leerReservas().map((dto) {
           return _convertirReserva(
             dto,
             espaciosRepository: espaciosRepository,
             usuariosRepository: usuariosRepository,
           );
         }).toList(),
       ) {
    final ids = _reservas.map((reserva) => reserva.id).toSet();
    if (ids.length != _reservas.length) {
      throw StateError('Hay identificadores de reserva duplicados.');
    }
  }

  List<Reserva> obtenerTodas() => List.unmodifiable(_reservas);

  List<Reserva> obtenerPorUsuario(String usuarioId) => List.unmodifiable(
    _reservas.where((reserva) => reserva.usuario.id == usuarioId),
  );

  Reserva? obtenerPorId(String id) {
    for (final reserva in _reservas) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }

  void registrarReservaTemporal(Reserva reserva) {
    if (_reservas.any((existente) => existente.id == reserva.id)) {
      throw StateError('La reserva ${reserva.id} ya está registrada.');
    }
    _reservas.add(reserva);
    notifyListeners();
  }

  static Reserva _convertirReserva(
    ReservaDto dto, {
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
  }) {
    final espacio = espaciosRepository.obtenerPorId(dto.espacioId);
    if (espacio == null) {
      throw StateError(
        'La reserva ${dto.id} referencia un espacio inexistente: ${dto.espacioId}.',
      );
    }
    final usuario = usuariosRepository.obtenerPorId(dto.usuarioId);
    if (usuario == null) {
      throw StateError(
        'La reserva ${dto.id} referencia un usuario inexistente: ${dto.usuarioId}.',
      );
    }

    final inicio = _parseFecha(dto.inicioIso, dto.id, 'inicio');
    final fin = _parseFecha(dto.finIso, dto.id, 'fin');
    if (!fin.isAfter(inicio)) {
      throw StateError('La reserva ${dto.id} termina antes de comenzar.');
    }
    if (dto.asistentes < 1 || dto.asistentes > espacio.aforo) {
      throw StateError(
        'El número de asistentes de ${dto.id} no cabe en ${espacio.nombre}.',
      );
    }
    if (!espacio.actividades.contains(dto.actividad)) {
      throw StateError(
        'La actividad de ${dto.id} no está admitida por ${espacio.nombre}.',
      );
    }
    if (dto.tarifaHoraCentimos < 0 || dto.moneda != espacio.moneda) {
      throw StateError('El precio o la moneda de ${dto.id} no son coherentes.');
    }

    final extras = dto.serviciosContratados.map((servicioDto) {
      final servicioDisponible = espacio.serviciosDisponibles
          .where((servicio) => servicio.id == servicioDto.servicioId)
          .firstOrNull;
      if (servicioDisponible == null ||
          servicioDisponible.precioCentimos != servicioDto.precioCentimos ||
          servicioDisponible.nombre != servicioDto.nombre) {
        throw StateError(
          'El extra ${servicioDto.servicioId} de ${dto.id} no coincide con la oferta del espacio.',
        );
      }
      return ServicioContratado(
        servicioId: servicioDto.servicioId,
        nombre: servicioDto.nombre,
        precioCentimos: servicioDto.precioCentimos,
      );
    }).toList();

    return Reserva(
      id: dto.id,
      espacio: espacio,
      usuario: usuario,
      actividad: dto.actividad,
      inicio: inicio,
      fin: fin,
      asistentes: dto.asistentes,
      estado: _convertirEstado(dto.estadoCodigo, dto.id),
      tarifaHoraCentimos: dto.tarifaHoraCentimos,
      moneda: dto.moneda,
      serviciosContratados: extras,
    );
  }

  static DateTime _parseFecha(String value, String reservaId, String campo) {
    final fecha = DateTime.tryParse(value);
    if (fecha == null) {
      throw FormatException('El $campo de la reserva $reservaId no es válido.');
    }
    return fecha;
  }

  static EstadoReserva _convertirEstado(String codigo, String reservaId) {
    return switch (codigo) {
      'CONF' => EstadoReserva.confirmada,
      'PEND' => EstadoReserva.pendiente,
      'CANC' => EstadoReserva.cancelada,
      _ => throw StateError(
        'La reserva $reservaId contiene un estado desconocido: $codigo.',
      ),
    };
  }
}
