import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/boton_perfil.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/perfil/view_models/perfil_view_model.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class ProfileHeader extends StatelessWidget {
  final String nombre;
  final String imagen;

  const ProfileHeader({super.key, required this.nombre, required this.imagen});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: Image.asset(
            imagen,
            width: 88,
            height: 88,
            fit: BoxFit.cover,
            semanticLabel: 'Foto de perfil de $nombre',
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: TextoApp(texto: nombre, tipo: TipoTexto.titulo),
          ),
        ),
      ],
    );
  }
}

class UserProfile extends StatefulWidget {
  final AppRepositories repositories;
  final SesionViewModel? sesionViewModel;

  const UserProfile({
    super.key,
    required this.repositories,
    this.sesionViewModel,
  });

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  late final PerfilViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PerfilViewModel(
      usuariosRepository: widget.repositories.usuarios,
      reservasRepository: widget.repositories.reservas,
      usuario: widget.sesionViewModel?.usuarioActual,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final usuario = _viewModel.usuario;
        return Scaffold(
          backgroundColor: AppColors.fondo,
          appBar: AppBarTardo(
            titulo: 'Reservas Tardos · Mi perfil',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/explorar');
              }
            },
          ),
          body: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SizedBox(
                width: constraints.maxWidth > 1000 ? 900 : constraints.maxWidth,
                height: constraints.maxHeight,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProfileHeader(
                              nombre: usuario.nombre,
                              imagen: usuario.imagenAsset,
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.only(left: 103),
                              child: Text(
                                usuario.correo,
                                style: const TextStyle(
                                  color: AppColors.textoSecundario,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: AppColors.verdeOscuro,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 12,
                        ),
                        child: Row(
                          children: [
                            _estadistica(
                              'Reservas activas',
                              _viewModel.reservasActivas,
                            ),
                            Container(
                              width: 1,
                              height: 56,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            _estadistica(
                              'Eventos organizados',
                              usuario.eventosOrganizados,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Cuenta y preferencias',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 62,
                      child: ButtonProfile(
                        texto: 'Mis reservas',
                        icono: CupertinoIcons.calendar,
                        color: Colors.white,
                        onPressed: () => context.go('/mis-reservas'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 62,
                      child: ButtonProfile(
                        texto: 'Mis eventos',
                        icono: CupertinoIcons.person_3_fill,
                        color: Colors.white,
                        onPressed: () => _mostrarAviso(
                          'La gestión de eventos estará disponible próximamente.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 3,
                        ),
                        secondary: const Icon(
                          CupertinoIcons.bell,
                          color: AppColors.verdeOscuro,
                        ),
                        title: const Text('Notificaciones'),
                        subtitle: const Text('Avisos sobre tus reservas'),
                        value: _viewModel.notificacionesActivadas,
                        onChanged: _viewModel.cambiarNotificaciones,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: _cerrarSesion,
                        icon: const Icon(Icons.logout),
                        label: const Text('Cerrar sesión'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.error
                                .withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _estadistica(String titulo, int valor) => Expanded(
    child: Column(
      children: [
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$valor',
          style: const TextStyle(fontSize: 28, color: Colors.white),
        ),
      ],
    ),
  );

  void _mostrarAviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          'Se cerrará tu sesión y se eliminará el borrador de reserva activo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (!mounted || confirmar != true) return;
    widget.sesionViewModel?.cerrarSesion();
    if (mounted) context.go('/login');
  }
}
