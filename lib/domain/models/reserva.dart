import 'espacio.dart';
import 'servicio_contratado.dart';
import 'usuario.dart';

enum EstadoReserva { confirmada, pendiente, cancelada }

class Reserva {
  final String id;
  final Espacio espacio;
  final Usuario usuario;
  final String actividad;
  final DateTime inicio;
  final DateTime fin;
  final int asistentes;
  final EstadoReserva estado;
  final int tarifaHoraCentimos;
  final String moneda;
  final List<ServicioContratado> serviciosContratados;

  Reserva({
    required this.id,
    required this.espacio,
    required this.usuario,
    required this.actividad,
    required this.inicio,
    required this.fin,
    required this.asistentes,
    required this.estado,
    required this.tarifaHoraCentimos,
    required this.moneda,
    required List<ServicioContratado> serviciosContratados,
  }) : serviciosContratados = List.unmodifiable(serviciosContratados);

  Duration get duracion => fin.difference(inicio);

  int get subtotalEspacioCentimos =>
      (tarifaHoraCentimos * duracion.inMinutes / 60).round();

  int get subtotalServiciosCentimos => serviciosContratados.fold(
    0,
    (total, servicio) => total + servicio.precioCentimos,
  );

  int get precioTotalCentimos =>
      subtotalEspacioCentimos + subtotalServiciosCentimos;

  Reserva copyWith({EstadoReserva? estado, Usuario? usuario}) => Reserva(
    id: id,
    espacio: espacio,
    usuario: usuario ?? this.usuario,
    actividad: actividad,
    inicio: inicio,
    fin: fin,
    asistentes: asistentes,
    estado: estado ?? this.estado,
    tarifaHoraCentimos: tarifaHoraCentimos,
    moneda: moneda,
    serviciosContratados: serviciosContratados,
  );

  bool get estaActiva =>
      estado != EstadoReserva.cancelada && fin.isAfter(DateTime.now());
}
