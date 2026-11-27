import 'comentario_dto.dart';
import 'contacto_local_dto.dart';
import 'disponibilidad_dia_dto.dart';
import 'servicio_extra_dto.dart';

class EspacioDto {
  final String id;
  final String nombre;
  final String descripcion;
  final String ubicacion;
  final String horario;
  final String condicionesUso;
  final int aforo;
  final String imagenAsset;
  final List<String> imagenesAssets;
  final String? sitioWeb;
  final List<String> actividades;
  final List<String> equipamiento;
  final List<ServicioExtraDto> serviciosDisponibles;
  final List<ComentarioDto> opiniones;
  final List<DisponibilidadDiaDto> disponibilidad;
  final int precioHoraCentimos;
  final String moneda;
  final ContactoLocalDto contacto;

  const EspacioDto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.ubicacion,
    required this.horario,
    required this.condicionesUso,
    required this.aforo,
    required this.imagenAsset,
    required this.imagenesAssets,
    required this.sitioWeb,
    required this.actividades,
    required this.equipamiento,
    required this.serviciosDisponibles,
    required this.opiniones,
    required this.disponibilidad,
    required this.precioHoraCentimos,
    required this.moneda,
    required this.contacto,
  });
}
