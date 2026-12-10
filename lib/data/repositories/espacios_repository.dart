import 'package:reservas_tardo/data/models/espacio_dto.dart';
import 'package:reservas_tardo/data/services/datos_simulados_service.dart';
import 'package:reservas_tardo/domain/models/comentario.dart';
import 'package:reservas_tardo/domain/models/contacto_local.dart';
import 'package:reservas_tardo/domain/models/disponibilidad_dia.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/domain/models/franja_disponibilidad.dart';
import 'package:reservas_tardo/domain/models/servicio_extra.dart';

class EspaciosRepository {
  final List<Espacio> _espacios;

  EspaciosRepository({required DatosSimuladosService service})
    : _espacios = List.unmodifiable(
        service.leerEspacios().map(_convertirEspacio).toList(),
      ) {
    _comprobarIdentificadores();
  }

  List<Espacio> obtenerTodos() => _espacios;

  Espacio? obtenerPorId(String id) {
    for (final espacio in _espacios) {
      if (espacio.id == id) return espacio;
    }
    return null;
  }

  void _comprobarIdentificadores() {
    final ids = _espacios.map((espacio) => espacio.id).toSet();
    if (ids.length != _espacios.length) {
      throw StateError('Hay identificadores de espacio duplicados.');
    }
  }

  static Espacio _convertirEspacio(EspacioDto dto) {
    if (dto.id.isEmpty ||
        dto.nombre.isEmpty ||
        dto.aforo <= 0 ||
        dto.precioHoraCentimos < 0 ||
        dto.actividades.isEmpty) {
      throw StateError(
        'Los datos de origen del espacio ${dto.id} no son válidos.',
      );
    }

    return Espacio(
      id: dto.id,
      nombre: dto.nombre,
      descripcion: dto.descripcion,
      ubicacion: dto.ubicacion,
      horario: dto.horario,
      condicionesUso: dto.condicionesUso,
      aforo: dto.aforo,
      imagenAsset: dto.imagenAsset,
      imagenesAssets: dto.imagenesAssets,
      sitioWeb: dto.sitioWeb,
      actividades: dto.actividades,
      equipamiento: dto.equipamiento,
      serviciosDisponibles: dto.serviciosDisponibles.map((servicio) {
        if (servicio.precioCentimos < 0) {
          throw StateError('El extra ${servicio.id} tiene un precio negativo.');
        }
        return ServicioExtra(
          id: servicio.id,
          nombre: servicio.nombre,
          descripcion: servicio.descripcion,
          precioCentimos: servicio.precioCentimos,
        );
      }).toList(),
      opiniones: dto.opiniones.map((opinion) {
        if (opinion.puntuacion < 1 || opinion.puntuacion > 5) {
          throw StateError(
            'La opinión ${opinion.id} debe tener una puntuación de 1 a 5.',
          );
        }
        return Comentario(
          id: opinion.id,
          autor: opinion.autor,
          fecha: _parseFecha(opinion.fechaIso, 'opinión ${opinion.id}'),
          texto: opinion.texto,
          puntuacion: opinion.puntuacion,
        );
      }).toList(),
      disponibilidad: dto.disponibilidad.map((dia) {
        final fecha = _parseFecha(dia.fechaIso, 'disponibilidad de ${dto.id}');
        return DisponibilidadDia(
          fecha: fecha,
          franjas: dia.franjas.map((franja) {
            return FranjaDisponibilidad(
              inicio: _combinarFechaYHora(
                fecha,
                franja.inicio,
                'inicio de franja de ${dto.id}',
              ),
              fin: _combinarFechaYHora(
                fecha,
                franja.fin,
                'fin de franja de ${dto.id}',
              ),
              disponible: franja.disponible,
            );
          }).toList(),
        );
      }).toList(),
      precioHoraCentimos: dto.precioHoraCentimos,
      moneda: dto.moneda,
      contacto: ContactoLocal(
        id: dto.contacto.id,
        nombre: dto.contacto.nombre,
        telefono: dto.contacto.telefono,
        correo: dto.contacto.correo,
      ),
    );
  }

  static DateTime _parseFecha(String value, String contexto) {
    final fecha = DateTime.tryParse(value);
    if (fecha == null) {
      throw FormatException('Fecha no válida para $contexto.', value);
    }
    return fecha;
  }

  static DateTime _combinarFechaYHora(
    DateTime fecha,
    String hora,
    String contexto,
  ) {
    final partes = hora.split(':');
    if (partes.length != 2) {
      throw FormatException('Hora no válida para $contexto.', hora);
    }
    final horas = int.tryParse(partes[0]);
    final minutos = int.tryParse(partes[1]);
    if (horas == null ||
        minutos == null ||
        horas < 0 ||
        horas > 23 ||
        minutos < 0 ||
        minutos > 59) {
      throw FormatException('Hora no válida para $contexto.', hora);
    }
    return DateTime(fecha.year, fecha.month, fecha.day, horas, minutos);
  }
}
