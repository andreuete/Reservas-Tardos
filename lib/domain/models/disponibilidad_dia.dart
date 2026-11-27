import 'franja_disponibilidad.dart';

class DisponibilidadDia {
  final DateTime fecha;
  final List<FranjaDisponibilidad> franjas;

  DisponibilidadDia({
    required this.fecha,
    required List<FranjaDisponibilidad> franjas,
  }) : franjas = List.unmodifiable(franjas);
}
