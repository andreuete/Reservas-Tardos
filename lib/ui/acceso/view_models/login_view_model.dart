import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class LoginViewModel extends ChangeNotifier {
  final UsuariosRepository usuariosRepository;
  String _error = '';

  LoginViewModel({required this.usuariosRepository});

  Usuario get usuarioDemo => usuariosRepository.obtenerUsuarioDemo();
  String get error => _error;

  String? validarNombreUsuario(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre de usuario no puede estar vacío.';
    }
    return null;
  }

  String? validarContrasena(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'La contraseña no puede estar vacía.';
    }
    return null;
  }

  Usuario? buscarUsuario(String nombreUsuario, String contrasena) {
    return usuariosRepository.obtenerPorNombreYContrasena(
      nombreUsuario,
      contrasena,
    );
  }

  bool intentarAcceso(String nombreUsuario, String contrasena) {
    final usuario = buscarUsuario(nombreUsuario, contrasena);
    if (usuario == null) {
      _error = 'Los datos de acceso no son correctos';
      notifyListeners();
      return false;
    }
    _error = '';
    notifyListeners();
    return true;
  }

  void limpiarError() {
    if (_error.isEmpty) return;
    _error = '';
    notifyListeners();
  }
}
