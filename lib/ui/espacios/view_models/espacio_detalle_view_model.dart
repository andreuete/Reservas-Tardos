import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/comentario.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';

class EspacioDetalleViewModel extends ChangeNotifier {
  final Espacio espacio;
  final String _nombreUsuario;
  final List<Comentario> _opiniones;
  int _siguienteOpinion = 0;

  EspacioDetalleViewModel({
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
    required String espacioId,
  }) : espacio = _obtenerEspacio(espaciosRepository, espacioId),
       _nombreUsuario = usuariosRepository.obtenerUsuarioDemo().nombre,
       _opiniones = List.of(
         _obtenerEspacio(espaciosRepository, espacioId).opiniones,
       );

  List<Comentario> get opiniones => List.unmodifiable(_opiniones);

  int get numeroOpiniones => _opiniones.length;

  double? get puntuacionMedia {
    if (_opiniones.isEmpty) return null;
    final total = _opiniones.fold<int>(
      0,
      (suma, opinion) => suma + opinion.puntuacion,
    );
    return total / _opiniones.length;
  }

  bool agregarOpinion(String texto, int puntuacion) {
    final contenido = texto.trim();
    if (contenido.isEmpty || puntuacion < 1 || puntuacion > 5) return false;
    _siguienteOpinion++;
    _opiniones.insert(
      0,
      Comentario(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}-$_siguienteOpinion',
        autor: _nombreUsuario,
        fecha: DateTime.now(),
        texto: contenido,
        puntuacion: puntuacion,
      ),
    );
    notifyListeners();
    return true;
  }

  static Espacio _obtenerEspacio(
    EspaciosRepository repository,
    String espacioId,
  ) {
    final espacio = repository.obtenerPorId(espacioId);
    if (espacio == null) {
      throw StateError('No existe el espacio $espacioId.');
    }
    return espacio;
  }
}
