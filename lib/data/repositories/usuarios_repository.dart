import 'package:reservas_tardo/data/services/datos_simulados_service.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class UsuariosRepository {
  final List<Usuario> _usuarios;

  UsuariosRepository({required DatosSimuladosService service})
    : _usuarios = service
          .leerUsuarios()
          .map(
            (dto) => Usuario(
              id: dto.id,
              nombre: dto.nombre,
              correo: dto.correo,
              contrasena: dto.contrasena,
              imagenAsset: dto.imagenAsset,
              eventosOrganizados: dto.eventosOrganizados,
            ),
          )
          .toList() {
    final ids = _usuarios.map((usuario) => usuario.id).toSet();
    if (ids.length != _usuarios.length) {
      throw StateError('Hay identificadores de usuario duplicados.');
    }
  }

  List<Usuario> obtenerTodos() => List.unmodifiable(_usuarios);

  Usuario? registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    final nombreNormalizado = nombre.trim().toLowerCase();
    final correoNormalizado = correo.trim().toLowerCase();
    if (_usuarios.any(
      (usuario) =>
          usuario.nombre.trim().toLowerCase() == nombreNormalizado ||
          usuario.correo.trim().toLowerCase() == correoNormalizado,
    )) {
      return null;
    }

    var siguienteId = _usuarios.length + 1;
    while (_usuarios.any((usuario) => usuario.id == 'usuario-$siguienteId')) {
      siguienteId++;
    }

    final usuarioDemo = obtenerUsuarioDemo();
    final usuario = Usuario(
      id: 'usuario-$siguienteId',
      nombre: nombre.trim(),
      correo: correo.trim(),
      contrasena: contrasena,
      imagenAsset: usuarioDemo.imagenAsset,
      eventosOrganizados: 0,
    );
    _usuarios.add(usuario);
    return usuario;
  }

  Usuario? obtenerPorId(String id) {
    for (final usuario in _usuarios) {
      if (usuario.id == id) return usuario;
    }
    return null;
  }

  Usuario obtenerUsuarioDemo() {
    final usuario = obtenerPorId('usuario-1');
    if (usuario == null) {
      throw StateError('No existe el usuario de demostración.');
    }
    return usuario;
  }

  Usuario? obtenerPorNombreYContrasena(String nombre, String contrasena) {
    final nombreNormalizado = nombre.trim().toLowerCase();
    for (final usuario in _usuarios) {
      if (usuario.nombre.trim().toLowerCase() == nombreNormalizado &&
          usuario.contrasena == contrasena) {
        return usuario;
      }
    }
    return null;
  }

  Usuario? obtenerPorNombreYCorreo(String nombre, String correo) {
    final nombreNormalizado = nombre.trim().toLowerCase();
    final correoNormalizado = correo.trim().toLowerCase();
    for (final usuario in _usuarios) {
      if (usuario.nombre.trim().toLowerCase() == nombreNormalizado &&
          usuario.correo.trim().toLowerCase() == correoNormalizado) {
        return usuario;
      }
    }
    return null;
  }
}
