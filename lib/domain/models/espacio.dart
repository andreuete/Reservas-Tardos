import 'comentario.dart';
import 'contacto_local.dart';
import 'disponibilidad_dia.dart';
import 'servicio_extra.dart';

class Espacio {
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
  final List<ServicioExtra> serviciosDisponibles;
  final List<Comentario> opiniones;
  final List<DisponibilidadDia> disponibilidad;
  final int precioHoraCentimos;
  final String moneda;
  final ContactoLocal contacto;

  Espacio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.ubicacion,
    required this.horario,
    required this.condicionesUso,
    required this.aforo,
    required this.imagenAsset,
    required List<String> imagenesAssets,
    required this.sitioWeb,
    required List<String> actividades,
    required List<String> equipamiento,
    required List<ServicioExtra> serviciosDisponibles,
    required List<Comentario> opiniones,
    required List<DisponibilidadDia> disponibilidad,
    required this.precioHoraCentimos,
    required this.moneda,
    required this.contacto,
  }) : imagenesAssets = List.unmodifiable(imagenesAssets),
       actividades = List.unmodifiable(actividades),
       equipamiento = List.unmodifiable(equipamiento),
       serviciosDisponibles = List.unmodifiable(serviciosDisponibles),
       opiniones = List.unmodifiable(opiniones),
       disponibilidad = List.unmodifiable(disponibilidad);
}
