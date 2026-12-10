import 'package:flutter/material.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/domain/models/servicio_contratado.dart';
import 'package:reservas_tardo/domain/models/servicio_extra.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  final EspaciosRepository _espaciosRepository;
  final Usuario usuario;
  Espacio _espacioSeleccionado;
  DateTime _inicio;
  DateTime _fin;
  String _actividadSeleccionada;
  int _asistentes = 1;
  final Set<String> _extrasSeleccionados = {};
  late final DateTime _inicioInicial;
  late final DateTime _finInicial;
  late final String _espacioInicialId;
  late final String _actividadInicial;
  late final int _asistentesInicial;
  late final Set<String> _extrasIniciales;

  NuevaReservaViewModel({
    required EspaciosRepository espaciosRepository,
    required this.usuario,
    String? espacioInicialId,
  }) : _espaciosRepository = espaciosRepository,
       _espacioSeleccionado = _resolverEspacio(
         espaciosRepository,
         espacioInicialId,
       ),
       _inicio = _inicioPredeterminado(),
       _fin = _inicioPredeterminado().add(const Duration(hours: 1)),
       _actividadSeleccionada = _resolverEspacio(
         espaciosRepository,
         espacioInicialId,
       ).actividades.first {
    _inicioInicial = _inicio;
    _finInicial = _fin;
    _espacioInicialId = _espacioSeleccionado.id;
    _actividadInicial = _actividadSeleccionada;
    _asistentesInicial = _asistentes;
    _extrasIniciales = Set<String>.unmodifiable({});
  }

  Espacio get espacioSeleccionado => _espacioSeleccionado;
  DateTime get inicio => _inicio;
  DateTime get fin => _fin;
  String get actividadSeleccionada => _actividadSeleccionada;
  int get asistentes => _asistentes;
  Set<String> get extrasSeleccionados => Set.unmodifiable(_extrasSeleccionados);
  List<ServicioExtra> get serviciosDisponibles =>
      _espacioSeleccionado.serviciosDisponibles;
  List<Espacio> get espacios => _espaciosRepository.obtenerTodos();
  List<String> get actividades => _espacioSeleccionado.actividades;
  bool get inicioPasado => _inicio.isBefore(DateTime.now());
  bool get horasEnPunto => _inicio.minute == 0 && _fin.minute == 0;
  bool get mismoDia =>
      _inicio.year == _fin.year &&
      _inicio.month == _fin.month &&
      _inicio.day == _fin.day;
  bool get duracionMinima =>
      !duracion.isNegative && duracion >= const Duration(hours: 1);
  bool get horarioValido =>
      !inicioPasado &&
      horasEnPunto &&
      mismoDia &&
      duracionMinima &&
      _fin.isAfter(_inicio);
  bool get disponibilidadValida => _espacioSeleccionado.disponibilidad.any(
    (dia) =>
        dia.fecha.year == _inicio.year &&
        dia.fecha.month == _inicio.month &&
        dia.fecha.day == _inicio.day &&
        mismoDia &&
        duracionMinima &&
        horasEnPunto &&
        dia.franjas.any(
          (franja) =>
              franja.disponible &&
              !_inicio.isBefore(franja.inicio) &&
              !_fin.isAfter(franja.fin),
        ),
  );
  Duration get duracion => _fin.difference(_inicio);
  bool get hayCambios =>
      _espacioSeleccionado.id != _espacioInicialId ||
      _inicio != _inicioInicial ||
      _fin != _finInicial ||
      _actividadSeleccionada != _actividadInicial ||
      _asistentes != _asistentesInicial ||
      !_extrasSeleccionados.containsAll(_extrasIniciales) ||
      !_extrasIniciales.containsAll(_extrasSeleccionados);

  List<ServicioExtra> get extrasElegidos => List.unmodifiable(
    _espacioSeleccionado.serviciosDisponibles.where(
      (servicio) => _extrasSeleccionados.contains(servicio.id),
    ),
  );

  int get subtotalEspacioCentimos =>
      (precioHoraCentimos * duracion.inMinutes / 60).round();

  int get subtotalExtrasCentimos => extrasElegidos.fold(
    0,
    (total, servicio) => total + servicio.precioCentimos,
  );

  int get precioHoraCentimos => _espacioSeleccionado.precioHoraCentimos;

  int get precioTotalCentimos =>
      subtotalEspacioCentimos + subtotalExtrasCentimos;

  bool get puedeConfirmar =>
      horarioValido &&
      disponibilidadValida &&
      actividades.contains(_actividadSeleccionada) &&
      _asistentes > 0 &&
      _asistentes <= _espacioSeleccionado.aforo;

  String get mensajeHorario {
    if (inicioPasado) return 'La hora de inicio no puede estar en el pasado.';
    if (!horasEnPunto) return 'Las horas deben comenzar en punto.';
    if (!mismoDia) return 'La entrada y la salida deben ser del mismo día.';
    if (!duracionMinima) return 'La reserva debe durar al menos una hora.';
    if (!_fin.isAfter(_inicio)) {
      return 'La hora de fin debe ser posterior a la de inicio.';
    }
    if (!disponibilidadValida) {
      return 'El horario elegido no está disponible para este espacio.';
    }
    return '';
  }

  void limpiar() {
    _espacioSeleccionado = _resolverEspacio(
      _espaciosRepository,
      _espacioInicialId,
    );
    _inicio = _inicioInicial;
    _fin = _finInicial;
    _actividadSeleccionada = _actividadInicial;
    _asistentes = _asistentesInicial;
    _extrasSeleccionados.clear();
    notifyListeners();
  }

  void seleccionarEspacio(String id) {
    final espacio = _resolverEspacio(_espaciosRepository, id);
    _espacioSeleccionado = espacio;
    if (!espacio.actividades.contains(_actividadSeleccionada)) {
      _actividadSeleccionada = espacio.actividades.first;
    }
    if (_asistentes > espacio.aforo) _asistentes = espacio.aforo;
    _extrasSeleccionados.clear();
    notifyListeners();
  }

  void seleccionarActividad(String actividad) {
    if (!actividades.contains(actividad)) return;
    _actividadSeleccionada = actividad;
    notifyListeners();
  }

  void seleccionarAsistentes(int asistentes) {
    if (asistentes < 1 || asistentes > _espacioSeleccionado.aforo) return;
    _asistentes = asistentes;
    notifyListeners();
  }

  void seleccionarDiaInicio(DateTime dia) {
    _inicio = DateTime(
      dia.year,
      dia.month,
      dia.day,
      _inicio.hour,
      _inicio.minute,
    );
    if (!_fin.isAfter(_inicio)) _fin = _inicio.add(const Duration(hours: 1));
    notifyListeners();
  }

  void seleccionarHoraInicio(TimeOfDay hora) {
    _inicio = DateTime(
      _inicio.year,
      _inicio.month,
      _inicio.day,
      hora.hour,
      hora.minute,
    );
    if (!_fin.isAfter(_inicio)) _fin = _inicio.add(const Duration(hours: 1));
    notifyListeners();
  }

  void seleccionarDiaFin(DateTime dia) {
    _fin = DateTime(dia.year, dia.month, dia.day, _fin.hour, _fin.minute);
    notifyListeners();
  }

  void seleccionarHoraFin(TimeOfDay hora) {
    _fin = DateTime(_fin.year, _fin.month, _fin.day, hora.hour, hora.minute);
    notifyListeners();
  }

  void alternarExtra(String id) {
    if (!serviciosDisponibles.any((servicio) => servicio.id == id)) return;
    if (!_extrasSeleccionados.add(id)) _extrasSeleccionados.remove(id);
    notifyListeners();
  }

  Reserva crearReserva() {
    if (!puedeConfirmar) {
      throw StateError('La solicitud no tiene un intervalo o aforo válido.');
    }

    final extrasContratados = extrasElegidos
        .map(
          (servicio) => ServicioContratado(
            servicioId: servicio.id,
            nombre: servicio.nombre,
            precioCentimos: servicio.precioCentimos,
          ),
        )
        .toList();

    return Reserva(
      id: 'solicitud-${DateTime.now().microsecondsSinceEpoch}',
      espacio: _espacioSeleccionado,
      usuario: usuario,
      actividad: _actividadSeleccionada,
      inicio: _inicio,
      fin: _fin,
      asistentes: _asistentes,
      estado: EstadoReserva.pendiente,
      tarifaHoraCentimos: precioHoraCentimos,
      moneda: _espacioSeleccionado.moneda,
      serviciosContratados: extrasContratados,
    );
  }

  static Espacio _resolverEspacio(EspaciosRepository repository, String? id) {
    final espacios = repository.obtenerTodos();
    if (espacios.isEmpty) {
      throw StateError('No hay espacios disponibles para reservar.');
    }
    if (id == null) return espacios.first;
    final espacio = repository.obtenerPorId(id);
    if (espacio == null) {
      throw StateError('No existe el espacio $id.');
    }
    return espacio;
  }

  static DateTime _inicioPredeterminado() {
    final ahora = DateTime.now();
    final manana = DateTime(ahora.year, ahora.month, ahora.day + 1);
    return DateTime(manana.year, manana.month, manana.day, 10);
  }
}
