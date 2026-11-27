import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

abstract final class DatosDemo {
  static const usuario = Usuario(
    id: 'usuario-1',
    nombre: 'Mapi Mientos',
    email: 'mapimientos69@gmail.com',
    imagen: 'assets/images/pimiento-sorpresa.jpeg',
    eventosOrganizados: 3,
  );

  static const espacios = <Espacio>[
    Espacio(
      id: 'sala-001',
      nombre: 'Sala Ágora',
      zona: 'Interior - Planta Baja',
      capacidad: 6,
      tipo: 'Reuniones',
      descripcion: 'Espacio insonorizado con mesa ovalada, pizarra de cristal y pantalla de 55 pulgadas para videollamadas rápidas.',
      imagen: 'assets/images/espacios/sala-01.jpeg',
      precioPorHora: 18,
    ),
    Espacio(
      id: 'sala-002',
      nombre: 'Auditorio Lumière',
      zona: 'Interior - Planta 1',
      capacidad: 80,
      tipo: 'Conferencias',
      descripcion: 'Sala escalonada con escenario, sistema de megafonía profesional, doble proyector láser y cabina de sonido.',
      imagen: 'assets/images/espacios/sala-02.jpeg',
      precioPorHora: 120,
    ),
    Espacio(
      id: 'sala-003',
      nombre: 'Terraza Mirador',
      zona: 'Exterior - Azotea',
      capacidad: 25,
      tipo: 'Eventos y Networking',
      descripcion: 'Espacio al aire libre parcialmente cubierto con pérgola bioclimática, mobiliario modular y barra de catering.',
      imagen: 'assets/images/espacios/sala-03.jpeg',
      precioPorHora: 40,
    ),
    Espacio(
      id: 'sala-004',
      nombre: 'Sala Horizon',
      zona: 'Interior - Planta 2',
      capacidad: 16,
      tipo: 'Presentaciones',
      descripcion: 'Sala ejecutiva con ventanales panorámicos, mesa imperial con tomas de corriente integradas y sistema de videoconferencia 4K.',
      imagen: 'assets/images/espacios/sala-04.jpeg',
      precioPorHora: 40,
    ),
    Espacio(
      id: 'sala-005',
      nombre: 'Cubículo Focus Norte',
      zona: 'Interior - Zona Coworking',
      capacidad: 2,
      tipo: 'Entrevistas',
      descripcion: 'Cabina privada con aislamiento acústico de alta densidad, ventilación silenciosa y escritorio ergonómico.',
      imagen: 'assets/images/espacios/sala-05.jpeg',
      precioPorHora: 10,
    ),
    Espacio(
      id: 'sala-006',
      nombre: 'Pabellón Jardín',
      zona: 'Exterior - Patio Central',
      capacidad: 40,
      tipo: 'Formación y Talleres',
      descripcion: 'Estructura acristalada rodeada de vegetación con apertura total hacia el jardín, ideal para dinámicas de grupo y talleres creativos.',
      imagen: 'assets/images/espacios/sala-06.jpeg',
      precioPorHora: 75,
    ),
    Espacio(
      id: 'sala-007',
      nombre: 'Sala canvas',
      zona: 'Interior - Planta 1',
      capacidad: 12,
      tipo: 'Talleres',
      descripcion: 'Paredes completamente escribibles, mesas móviles apilables y kit completo de material para sesiones de Design Thinking.',
      imagen: 'assets/images/espacios/sala-07.jpeg',
      precioPorHora: 32.50,
    ),
    Espacio(
      id: 'sala-008',
      nombre: 'Sala Junta Directiva',
      zona: 'Interior - Planta 3',
      capacidad: 10,
      tipo: 'Talleres',
      descripcion: 'Sala de alta dirección con sillones de piel, pantalla táctil interactiva de 85 pulgadas y servicio de café incluido.',
      imagen: 'assets/images/espacios/sala-08.jpeg',
      precioPorHora: 55,
    ),
  ];

  static final reservas = List<Reserva>.unmodifiable([
    Reserva(
      id: 'reserva-1',
      espacio: espacios[0],
      inicio: DateTime(2026, 11, 21, 21),
      fin: DateTime(2026, 11, 21, 22),
      precio: 120,
    ),
    Reserva(
      id: 'reserva-2',
      espacio: espacios[1],
      inicio: DateTime(2026, 11, 22, 18),
      fin: DateTime(2026, 11, 22, 20),
      precio: 300,
    ),
    Reserva(
      id: 'reserva-3',
      espacio: espacios[0],
      inicio: DateTime(2026, 11, 24, 21),
      fin: DateTime(2026, 11, 24, 22),
      precio: 120,
    ),
  ]);
}
