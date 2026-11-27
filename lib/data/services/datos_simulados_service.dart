import 'package:reservas_tardo/data/models/espacio_dto.dart';
import 'package:reservas_tardo/data/models/reserva_dto.dart';
import 'package:reservas_tardo/data/models/usuario_dto.dart';
import 'package:reservas_tardo/data/services/datos_demo.dart';

class DatosSimuladosService {
  final List<EspacioDto> _espacios;
  final List<UsuarioDto> _usuarios;
  final List<ReservaDto> _reservas;

  DatosSimuladosService({
    List<EspacioDto>? espacios,
    List<UsuarioDto>? usuarios,
    List<ReservaDto>? reservas,
    DateTime? fechaBase,
  }) : _espacios = List.unmodifiable(
         espacios ?? DatosDemo.crearEspacios(fechaBase: fechaBase),
       ),
       _usuarios = List.unmodifiable(usuarios ?? [DatosDemo.usuario]),
       _reservas = List.unmodifiable(
         reservas ?? DatosDemo.crearReservas(fechaBase: fechaBase),
       );

  List<EspacioDto> leerEspacios() => _espacios;

  List<UsuarioDto> leerUsuarios() => _usuarios;

  List<ReservaDto> leerReservas() => _reservas;
}
