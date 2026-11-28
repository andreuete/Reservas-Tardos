import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class PerfilViewModel extends ChangeNotifier {
  late final Usuario usuario;
  late final int reservasActivas;
  bool _notificacionesActivadas = true;

  PerfilViewModel({
    required UsuariosRepository usuariosRepository,
    required ReservasRepository reservasRepository,
    Usuario? usuario,
  }) {
    this.usuario = usuario ?? usuariosRepository.obtenerUsuarioDemo();
    reservasActivas = reservasRepository
        .obtenerPorUsuario(this.usuario.id)
        .where((reserva) => reserva.estaActiva)
        .length;
  }

  bool get notificacionesActivadas => _notificacionesActivadas;

  void cambiarNotificaciones(bool activadas) {
    _notificacionesActivadas = activadas;
    notifyListeners();
  }
}
