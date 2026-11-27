class ComentarioDto {
  final String id;
  final String autor;
  final String fechaIso;
  final String texto;
  final int puntuacion;

  const ComentarioDto({
    required this.id,
    required this.autor,
    required this.fechaIso,
    required this.texto,
    required this.puntuacion,
  });
}
