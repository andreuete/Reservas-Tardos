import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class LoginViewModel {
  final UsuariosRepository usuariosRepository;

  LoginViewModel({required this.usuariosRepository});

  Usuario get usuarioDemo => usuariosRepository.obtenerUsuarioDemo();
}
