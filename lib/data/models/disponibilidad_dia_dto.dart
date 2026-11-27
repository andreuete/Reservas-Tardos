import 'franja_disponibilidad_dto.dart';

class DisponibilidadDiaDto {
  final String fechaIso;
  final List<FranjaDisponibilidadDto> franjas;

  const DisponibilidadDiaDto({
    required this.fechaIso,
    required this.franjas,
  });
}
