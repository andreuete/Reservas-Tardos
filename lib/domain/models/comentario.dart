class Comentario {
  final String id;
  final String autor;
  final DateTime fecha;
  final String texto;
  final int puntuacion;

  const Comentario({
    required this.id,
    required this.autor,
    required this.fecha,
    required this.texto,
    required this.puntuacion,
  });
}
