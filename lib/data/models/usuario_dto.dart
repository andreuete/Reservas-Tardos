class UsuarioDto {
  final String id;
  final String nombre;
  final String correo;
  final String contrasena;
  final String imagenAsset;
  final int eventosOrganizados;

  const UsuarioDto({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.imagenAsset,
    required this.eventosOrganizados,
  });
}
