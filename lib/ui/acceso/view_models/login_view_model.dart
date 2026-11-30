import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class LoginViewModel extends ChangeNotifier {
  final UsuariosRepository usuariosRepository;
  String _error = '';

  LoginViewModel({required this.usuariosRepository});

  Usuario get usuarioDemo => usuariosRepository.obtenerUsuarioDemo();
  String get error => _error;

  String? validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre no puede estar vacío.';
    }
    return null;
  }

  String? validarCorreo(String? valor) {
    final correo = valor?.trim() ?? '';
    if (correo.isEmpty) return 'El correo no puede estar vacío.';
    final formato = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!formato.hasMatch(correo)) {
      return 'Introduce un correo con formato válido.';
    }
    return null;
  }

  Usuario? buscarUsuario(String nombre, String correo) {
    return usuariosRepository.obtenerPorNombreYCorreo(nombre, correo);
  }

  bool intentarAcceso(String nombre, String correo) {
    final usuario = buscarUsuario(nombre, correo);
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
