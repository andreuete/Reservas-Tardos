import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class RegistroViewModel {
  final UsuariosRepository usuariosRepository;
  String _error = '';

  RegistroViewModel({required this.usuariosRepository});

  String get error => _error;

  String? validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre de usuario no puede estar vacío.';
    }
    return null;
  }

  String? validarNombreDisponible(String? valor) {
    final nombre = valor?.trim() ?? '';
    if (nombre.isEmpty) return 'El nombre de usuario no puede estar vacío.';
    if (usuariosRepository.obtenerTodos().any(
      (usuario) => usuario.nombre.trim().toLowerCase() == nombre.toLowerCase(),
    )) {
      return 'Este usuario ya está registrado';
    }
    return null;
  }

  String? validarCorreo(String? valor) {
    final correo = valor?.trim() ?? '';
    if (correo.isEmpty) return 'El correo electrónico no puede estar vacío.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      return 'Introduce un correo electrónico válido.';
    }
    if (usuariosRepository.obtenerTodos().any(
      (usuario) => usuario.correo.trim().toLowerCase() == correo.toLowerCase(),
    )) {
      return 'Este correo ya está registrado';
    }
    return null;
  }

  String? validarContrasena(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'La contraseña no puede estar vacía.';
    }
    return null;
  }

  String? validarConfirmacion(String? valor, String contrasena) {
    if (valor == null || valor.isEmpty) return 'Confirma la contraseña.';
    if (valor != contrasena) return 'Las contraseñas no coinciden.';
    return null;
  }

  Usuario? registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    final usuario = usuariosRepository.registrarUsuario(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
    );
    _error = usuario == null ? 'Este usuario o correo ya está registrado' : '';
    return usuario;
  }
}
