import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/data/services/datos_simulados_service.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class AppRepositories {
  final EspaciosRepository espacios;
  final UsuariosRepository usuarios;
  final ReservasRepository reservas;
  final SesionViewModel sesion;

  factory AppRepositories.demo() {
    final service = DatosSimuladosService();
    final espacios = EspaciosRepository(service: service);
    final usuarios = UsuariosRepository(service: service);
    final reservas = ReservasRepository(
      service: service,
      espaciosRepository: espacios,
      usuariosRepository: usuarios,
    );
    final sesion = SesionViewModel(usuariosRepository: usuarios);
    return AppRepositories(
      espacios: espacios,
      usuarios: usuarios,
      reservas: reservas,
      sesion: sesion,
    );
  }

  const AppRepositories({
    required this.espacios,
    required this.usuarios,
    required this.reservas,
    required this.sesion,
  });
}
