import 'package:reservas_tardo/data/services/datos_simulados_service.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class UsuariosRepository {
  final List<Usuario> _usuarios;

  UsuariosRepository({required DatosSimuladosService service})
    : _usuarios = List.unmodifiable(
        service.leerUsuarios().map(
          (dto) => Usuario(
            id: dto.id,
            nombre: dto.nombre,
            correo: dto.correo,
            contrasena: dto.contrasena,
            imagenAsset: dto.imagenAsset,
            eventosOrganizados: dto.eventosOrganizados,
          ),
        ),
      ) {
    final ids = _usuarios.map((usuario) => usuario.id).toSet();
    if (ids.length != _usuarios.length) {
      throw StateError('Hay identificadores de usuario duplicados.');
    }
  }

  List<Usuario> obtenerTodos() => _usuarios;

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
