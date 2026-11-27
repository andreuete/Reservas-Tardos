import 'servicio_contratado_dto.dart';

class ReservaDto {
  final String id;
  final String espacioId;
  final String usuarioId;
  final String actividad;
  final String inicioIso;
  final String finIso;
  final int asistentes;
  final String estadoCodigo;
  final int tarifaHoraCentimos;
  final String moneda;
  final List<ServicioContratadoDto> serviciosContratados;

  const ReservaDto({
    required this.id,
    required this.espacioId,
    required this.usuarioId,
    required this.actividad,
    required this.inicioIso,
    required this.finIso,
    required this.asistentes,
    required this.estadoCodigo,
    required this.tarifaHoraCentimos,
    required this.moneda,
    required this.serviciosContratados,
  });
}
