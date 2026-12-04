import 'package:reservas_tardo/data/models/comentario_dto.dart';
import 'package:reservas_tardo/data/models/contacto_local_dto.dart';
import 'package:reservas_tardo/data/models/disponibilidad_dia_dto.dart';
import 'package:reservas_tardo/data/models/espacio_dto.dart';
import 'package:reservas_tardo/data/models/franja_disponibilidad_dto.dart';
import 'package:reservas_tardo/data/models/reserva_dto.dart';
import 'package:reservas_tardo/data/models/servicio_contratado_dto.dart';
import 'package:reservas_tardo/data/models/servicio_extra_dto.dart';
import 'package:reservas_tardo/data/models/usuario_dto.dart';

abstract final class DatosDemo {
  static const usuario = UsuarioDto(
    id: 'usuario-1',
    nombre: 'Mapi Mientos',
    correo: 'mapimientos69@gmail.com',
    contrasena: 'demo1234',
    imagenAsset: 'assets/images/pimiento-sorpresa.jpeg',
    eventosOrganizados: 3,
  );

  static List<EspacioDto> crearEspacios({DateTime? fechaBase}) {
    final hoy = _inicioDelDia(fechaBase ?? DateTime.now());
    return [
      _crearEspacio(
        fechaBase: hoy,
        indice: 0,
        id: 'sala-001',
        nombre: 'Sala Ágora',
        descripcion: 'Espacio insonorizado con mesa ovalada, pizarra de cristal y pantalla para videollamadas.',
        ubicacion: 'Interior · Planta baja',
        horario: 'Lunes a viernes, 08:00–22:00',
        condicionesUso: 'Dejar la sala ordenada al finalizar.',
        aforo: 6,
        imagen: 'sala-01.jpeg',
        sitioWeb: 'https://reservastardos.example/sala-agora',
        actividades: const ['Reunión', 'Entrevista', 'Formación'],
        equipamiento: const ['Pantalla 55″', 'Pizarra de cristal', 'Wi-Fi'],
        precioHoraCentimos: 1800,
        contacto: _contacto('contacto-1', 'Ariadna Soler'),
        extras: const [
          ServicioExtraDto(
            id: 'agora-cafe',
            nombre: 'Pausa de café',
            descripcion: 'Café e infusiones para el grupo.',
            precioCentimos: 1200,
          ),
          ServicioExtraDto(
            id: 'agora-limpieza',
            nombre: 'Limpieza adicional',
            descripcion: 'Limpieza al terminar la sesión.',
            precioCentimos: 800,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 1,
        id: 'sala-002',
        nombre: 'Auditorio Lumière',
        descripcion: 'Sala escalonada con escenario, megafonía profesional y doble proyector.',
        ubicacion: 'Interior · Planta 1',
        horario: 'Todos los días, 08:00–23:00',
        condicionesUso: 'El montaje técnico debe acordarse con el contacto.',
        aforo: 80,
        imagen: 'sala-02.jpeg',
        sitioWeb: 'https://reservastardos.example/auditorio',
        actividades: const ['Conferencia', 'Presentación', 'Formación'],
        equipamiento: const [
          'Doble proyector',
          'Megafonía',
          'Cabina de sonido',
        ],
        precioHoraCentimos: 12000,
        contacto: _contacto('contacto-2', 'Bruno Vidal'),
        extras: const [
          ServicioExtraDto(
            id: 'auditorio-tecnico',
            nombre: 'Técnico de sonido',
            descripcion: 'Asistencia técnica durante el evento.',
            precioCentimos: 2500,
          ),
          ServicioExtraDto(
            id: 'auditorio-cafe',
            nombre: 'Servicio de café',
            descripcion: 'Café e infusiones para los asistentes.',
            precioCentimos: 3500,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 2,
        id: 'sala-003',
        nombre: 'Terraza Mirador',
        descripcion: 'Terraza parcialmente cubierta con mobiliario modular y barra de catering.',
        ubicacion: 'Exterior · Azotea',
        horario: 'Todos los días, 10:00–22:00',
        condicionesUso: 'Respetar el horario de descanso del edificio.',
        aforo: 25,
        imagen: 'sala-03.jpeg',
        sitioWeb: null,
        actividades: const ['Networking', 'Celebración', 'Presentación'],
        equipamiento: const ['Pérgola', 'Mobiliario modular', 'Barra de apoyo'],
        precioHoraCentimos: 4000,
        contacto: _contacto('contacto-3', 'Carla Pons'),
        extras: const [
          ServicioExtraDto(
            id: 'terraza-decoracion',
            nombre: 'Decoración básica',
            descripcion: 'Decoración sencilla para el evento.',
            precioCentimos: 1800,
          ),
          ServicioExtraDto(
            id: 'terraza-catering',
            nombre: 'Catering',
            descripcion: 'Preparación de una mesa de catering.',
            precioCentimos: 4200,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 3,
        id: 'sala-004',
        nombre: 'Sala Horizon',
        descripcion:
            'Sala ejecutiva con ventanales panorámicos y videoconferencia 4K.',
        ubicacion: 'Interior · Planta 2',
        horario: 'Lunes a viernes, 08:00–21:00',
        condicionesUso: 'No mover el equipo de videoconferencia.',
        aforo: 16,
        imagen: 'sala-04.jpeg',
        sitioWeb: null,
        actividades: const ['Reunión', 'Presentación', 'Entrevista'],
        equipamiento: const ['Videoconferencia 4K', 'Pantalla táctil', 'Wi-Fi'],
        precioHoraCentimos: 4000,
        contacto: _contacto('contacto-1', 'Ariadna Soler'),
        extras: const [
          ServicioExtraDto(
            id: 'horizon-cafe',
            nombre: 'Pausa de café',
            descripcion: 'Café e infusiones para el grupo.',
            precioCentimos: 1500,
          ),
          ServicioExtraDto(
            id: 'horizon-soporte',
            nombre: 'Soporte audiovisual',
            descripcion: 'Preparación de la videoconferencia.',
            precioCentimos: 1000,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 4,
        id: 'sala-005',
        nombre: 'Cubículo Focus Norte',
        descripcion:
            'Cabina privada con aislamiento acústico y escritorio ergonómico.',
        ubicacion: 'Interior · Zona coworking',
        horario: 'Todos los días, 07:00–23:00',
        condicionesUso: 'Uso recomendado para un máximo de dos personas.',
        aforo: 2,
        imagen: 'sala-05.jpeg',
        sitioWeb: null,
        actividades: const ['Entrevista', 'Videollamada', 'Trabajo individual'],
        equipamiento: const ['Aislamiento acústico', 'Escritorio', 'Wi-Fi'],
        precioHoraCentimos: 1000,
        contacto: _contacto('contacto-2', 'Bruno Vidal'),
        extras: const [
          ServicioExtraDto(
            id: 'focus-cafe',
            nombre: 'Pausa de café',
            descripcion: 'Café o infusión individual.',
            precioCentimos: 400,
          ),
          ServicioExtraDto(
            id: 'focus-pantalla',
            nombre: 'Pantalla auxiliar',
            descripcion: 'Monitor externo durante la reserva.',
            precioCentimos: 600,
          ),
        ],
        opiniones: false,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 5,
        id: 'sala-006',
        nombre: 'Pabellón Jardín',
        descripcion: 'Estructura acristalada junto al jardín, adecuada para talleres y dinámicas.',
        ubicacion: 'Exterior · Patio central',
        horario: 'Todos los días, 09:00–21:00',
        condicionesUso: 'El mobiliario debe devolverse a su posición inicial.',
        aforo: 40,
        imagen: 'sala-06.jpeg',
        sitioWeb: 'https://reservastardos.example/pabellon-jardin',
        actividades: const ['Formación', 'Taller', 'Celebración'],
        equipamiento: const ['Pared acristalada', 'Mesas móviles', 'Jardín'],
        precioHoraCentimos: 7500,
        contacto: _contacto('contacto-3', 'Carla Pons'),
        extras: const [
          ServicioExtraDto(
            id: 'jardin-montaje',
            nombre: 'Montaje de taller',
            descripcion: 'Preparación de mesas para trabajo en grupo.',
            precioCentimos: 1800,
          ),
          ServicioExtraDto(
            id: 'jardin-catering',
            nombre: 'Catering',
            descripcion: 'Preparación de una mesa de catering.',
            precioCentimos: 4000,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 6,
        id: 'sala-007',
        nombre: 'Sala Canvas',
        descripcion:
            'Sala creativa con paredes escribibles y mesas móviles apilables.',
        ubicacion: 'Interior · Planta 1',
        horario: 'Lunes a viernes, 08:00–22:00',
        condicionesUso: 'Borrar las pizarras al finalizar.',
        aforo: 12,
        imagen: 'sala-07.jpeg',
        sitioWeb: null,
        actividades: const ['Taller', 'Formación', 'Design thinking'],
        equipamiento: const ['Paredes escribibles', 'Mesas móviles', 'Wi-Fi'],
        precioHoraCentimos: 3250,
        contacto: _contacto('contacto-1', 'Ariadna Soler'),
        extras: const [
          ServicioExtraDto(
            id: 'canvas-material',
            nombre: 'Material creativo',
            descripcion: 'Rotuladores y notas adhesivas.',
            precioCentimos: 900,
          ),
          ServicioExtraDto(
            id: 'canvas-cafe',
            nombre: 'Pausa de café',
            descripcion: 'Café e infusiones para el grupo.',
            precioCentimos: 1200,
          ),
        ],
        opiniones: true,
      ),
      _crearEspacio(
        fechaBase: hoy,
        indice: 7,
        id: 'sala-008',
        nombre: 'Sala Junta Directiva',
        descripcion: 'Sala de alta dirección con pantalla táctil interactiva y mesa imperial.',
        ubicacion: 'Interior · Planta 3',
        horario: 'Lunes a viernes, 08:00–21:00',
        condicionesUso:
            'El servicio de café incluido no es un extra contratable.',
        aforo: 10,
        imagen: 'sala-08.jpeg',
        sitioWeb: null,
        actividades: const ['Reunión', 'Presentación', 'Taller'],
        equipamiento: const ['Pantalla táctil 85″', 'Mesa imperial', 'Wi-Fi'],
        precioHoraCentimos: 5500,
        contacto: _contacto('contacto-2', 'Bruno Vidal'),
        extras: const [
          ServicioExtraDto(
            id: 'junta-tecnico',
            nombre: 'Soporte audiovisual',
            descripcion: 'Preparación de la pantalla interactiva.',
            precioCentimos: 900,
          ),
          ServicioExtraDto(
            id: 'junta-catering',
            nombre: 'Catering',
            descripcion: 'Preparación de una mesa de catering.',
            precioCentimos: 2500,
          ),
        ],
        opiniones: true,
      ),
    ];
  }

  static List<ReservaDto> crearReservas({DateTime? fechaBase}) {
    final hoy = _inicioDelDia(fechaBase ?? DateTime.now());
    final inicioPrimera = hoy.add(const Duration(days: 2, hours: 10));
    final inicioSegunda = hoy.add(const Duration(days: 3, hours: 15));
    final inicioTercera = hoy
        .subtract(const Duration(days: 5))
        .add(const Duration(hours: 11));

    return [
      ReservaDto(
        id: 'reserva-1',
        espacioId: 'sala-001',
        usuarioId: usuario.id,
        actividad: 'Reunión',
        inicioIso: inicioPrimera.toIso8601String(),
        finIso: inicioPrimera.add(const Duration(hours: 2)).toIso8601String(),
        asistentes: 5,
        estadoCodigo: 'CONF',
        tarifaHoraCentimos: 1800,
        moneda: 'EUR',
        serviciosContratados: const [
          ServicioContratadoDto(
            servicioId: 'agora-cafe',
            nombre: 'Pausa de café',
            precioCentimos: 1200,
          ),
        ],
      ),
      ReservaDto(
        id: 'reserva-2',
        espacioId: 'sala-002',
        usuarioId: usuario.id,
        actividad: 'Conferencia',
        inicioIso: inicioSegunda.toIso8601String(),
        finIso: inicioSegunda.add(const Duration(hours: 2)).toIso8601String(),
        asistentes: 45,
        estadoCodigo: 'PEND',
        tarifaHoraCentimos: 12000,
        moneda: 'EUR',
        serviciosContratados: const [
          ServicioContratadoDto(
            servicioId: 'auditorio-tecnico',
            nombre: 'Técnico de sonido',
            precioCentimos: 2500,
          ),
        ],
      ),
      ReservaDto(
        id: 'reserva-3',
        espacioId: 'sala-003',
        usuarioId: usuario.id,
        actividad: 'Networking',
        inicioIso: inicioTercera.toIso8601String(),
        finIso: inicioTercera.add(const Duration(hours: 2)).toIso8601String(),
        asistentes: 20,
        estadoCodigo: 'CANC',
        tarifaHoraCentimos: 4000,
        moneda: 'EUR',
        serviciosContratados: const [],
      ),
    ];
  }

  static EspacioDto _crearEspacio({
    required DateTime fechaBase,
    required int indice,
    required String id,
    required String nombre,
    required String descripcion,
    required String ubicacion,
    required String horario,
    required String condicionesUso,
    required int aforo,
    required String imagen,
    required String? sitioWeb,
    required List<String> actividades,
    required List<String> equipamiento,
    required int precioHoraCentimos,
    required ContactoLocalDto contacto,
    required List<ServicioExtraDto> extras,
    required bool opiniones,
  }) {
    final imagenAsset = 'assets/images/espacios/$imagen';
    final diasDisponibilidad = List.generate(7, (dia) {
      final fecha = fechaBase.add(Duration(days: dia));
      return DisponibilidadDiaDto(
        fechaIso: fecha.toIso8601String(),
        franjas: [
          _franja('09:00', '11:00', (dia + indice) % 3 != 0),
          _franja('11:00', '13:00', (dia + indice) % 3 != 1),
          _franja('15:00', '17:00', (dia + indice) % 3 != 2),
        ],
      );
    });

    final opinionesDemo = opiniones
        ? [
            ComentarioDto(
              id: '$id-opinion-1',
              autor: 'Alex Ríos',
              fechaIso: fechaBase
                  .subtract(Duration(days: 12 + indice))
                  .toIso8601String(),
              texto: 'Un espacio cómodo y bien equipado para el evento.',
              puntuacion: 4 + indice % 2,
            ),
            ComentarioDto(
              id: '$id-opinion-2',
              autor: 'Noa Serra',
              fechaIso: fechaBase
                  .subtract(Duration(days: 25 + indice))
                  .toIso8601String(),
              texto: 'La ubicación y la atención fueron muy buenas.',
              puntuacion: 4,
            ),
          ]
        : <ComentarioDto>[];

    return EspacioDto(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      ubicacion: ubicacion,
      horario: horario,
      condicionesUso: condicionesUso,
      aforo: aforo,
      imagenAsset: imagenAsset,
      imagenesAssets: [imagenAsset],
      sitioWeb: sitioWeb,
      actividades: actividades,
      equipamiento: equipamiento,
      serviciosDisponibles: extras,
      opiniones: opinionesDemo,
      disponibilidad: diasDisponibilidad,
      precioHoraCentimos: precioHoraCentimos,
      moneda: 'EUR',
      contacto: contacto,
    );
  }

  static FranjaDisponibilidadDto _franja(
    String inicio,
    String fin,
    bool disponible,
  ) {
    return FranjaDisponibilidadDto(
      inicio: inicio,
      fin: fin,
      disponible: disponible,
    );
  }

  static ContactoLocalDto _contacto(String id, String nombre) {
    return ContactoLocalDto(
      id: id,
      nombre: nombre,
      telefono: '+34 900 000 00${id.substring(id.length - 1)}',
      correo: 'reservas${id.substring(id.length - 1)}@reservastardos.example',
    );
  }

  static DateTime _inicioDelDia(DateTime fecha) =>
      DateTime(fecha.year, fecha.month, fecha.day);
}
