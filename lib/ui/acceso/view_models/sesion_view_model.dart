import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/usuario.dart';

class SesionViewModel extends ChangeNotifier {
  final UsuariosRepository usuariosRepository;
  Usuario? _usuarioActual;
  String? _destinoPendiente;
  bool _borradoresActivos = false;
  bool _borradorModificado = false;
  void Function()? _limpiarBorradorCallback;

  SesionViewModel({required this.usuariosRepository});

  Usuario? get usuarioActual => _usuarioActual;
  Usuario? get usuarioSesion => _usuarioActual;
  bool get haySesion => _usuarioActual != null;
  String? get destinoPendiente => _destinoPendiente;
  bool get hayBorradorActivo => _borradoresActivos;
  bool get hayBorradorModificado => _borradorModificado;

  Usuario? consultarSesion() => _usuarioActual;

  void iniciarSesion(Usuario usuario) {
    if (_usuarioActual?.id == usuario.id) return;
    if (_usuarioActual != null) {
      limpiarBorradores();
    }
    _usuarioActual = usuario;
    notifyListeners();
  }

  void iniciarSesionDemostracion() {
    iniciarSesion(usuariosRepository.obtenerUsuarioDemo());
  }

  void guardarDestinoPendiente(String destino) {
    _destinoPendiente = destino;
  }

  String? consumirDestinoPendiente() {
    final destino = _destinoPendiente;
    _destinoPendiente = null;
    return destino;
  }

  void marcarBorradorActivo() {
    _borradoresActivos = true;
  }

  void marcarBorradorModificado(bool modificado) {
    if (_borradorModificado == modificado) return;
    _borradorModificado = modificado;
  }

  void registrarLimpiadorBorrador(void Function() limpiar) {
    _limpiarBorradorCallback = limpiar;
  }

  void liberarLimpiadorBorrador() {
    _limpiarBorradorCallback = null;
  }

  void limpiarBorradores() {
    if (!_borradoresActivos) return;
    final limpiar = _limpiarBorradorCallback;
    _borradoresActivos = false;
    _borradorModificado = false;
    _limpiarBorradorCallback = null;
    limpiar?.call();
  }

  void cerrarSesion() {
    _usuarioActual = null;
    _destinoPendiente = null;
    limpiarBorradores();
    notifyListeners();
  }
}
