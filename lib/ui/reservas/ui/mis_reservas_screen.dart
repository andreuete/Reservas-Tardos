import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/reserva_tarjeta.dart';
import 'package:reservas_tardo/ui/reservas/view_models/mis_reservas_view_model.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class MisReservasScreen extends StatefulWidget {
  final AppRepositories repositories;
  final SesionViewModel? sesionViewModel;

  const MisReservasScreen({
    super.key,
    required this.repositories,
    this.sesionViewModel,
  });

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  late final MisReservasViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MisReservasViewModel(
      reservasRepository: widget.repositories.reservas,
      usuariosRepository: widget.repositories.usuarios,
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
      builder: (context, _) => Scaffold(
        appBar: AppBarTardo(
          titulo: 'Mis reservas',
          onPerfil: () => context.push('/perfil'),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth > 1000 ? 900 : constraints.maxWidth,
              height: constraints.maxHeight,
              child: _viewModel.reservas.isEmpty
                  ? _estadoVacio(context)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                      children: [
                        Text(
                          'Tus próximos planes',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Aquí tienes todos los detalles de tus reservas.',
                          style: TextStyle(color: AppColors.textoSecundario),
                        ),
                        const SizedBox(height: 20),
                        ..._viewModel.reservas.map(
                          (reserva) => ReservaTarjeta(reserva: reserva),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.superficieSuave,
              ),
              child: const Icon(
                Icons.event_available_outlined,
                size: 46,
                color: AppColors.verde,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Todavía no hay planes en tu agenda',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Todavía no tienes reservas. Explora los espacios.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textoSecundario, height: 1.5),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => context.go('/explorar'),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Explorar espacios'),
            ),
          ],
        ),
      ),
    );
  }
}
