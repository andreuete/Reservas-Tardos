import 'package:flutter/foundation.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';

class EspaciosViewModel extends ChangeNotifier {
  final List<Espacio> espacios;

  EspaciosViewModel({required EspaciosRepository espaciosRepository})
    : espacios = espaciosRepository.obtenerTodos();
}
