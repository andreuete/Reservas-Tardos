import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class MisReservasViewModel extends ChangeNotifier {
  final ReservasRepository reservasRepository;
  final String _usuarioId;

  MisReservasViewModel({
    required this.reservasRepository,
    required UsuariosRepository usuariosRepository,
    Usuario? usuario,
  }) : _usuarioId = (usuario ?? usuariosRepository.obtenerUsuarioDemo()).id {
    reservasRepository.addListener(_notificarCambios);
  }

  List<Reserva> get reservas =>
      reservasRepository.obtenerPorUsuario(_usuarioId);

  void _notificarCambios() => notifyListeners();

  @override
  void dispose() {
    reservasRepository.removeListener(_notificarCambios);
    super.dispose();
  }
}
