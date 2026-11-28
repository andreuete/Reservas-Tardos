import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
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
        body: _viewModel.reservas.isEmpty
            ? const Center(
                child: Text(
                  'Todavía no tienes reservas. Explora los espacios.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: _viewModel.reservas
                    .map((reserva) => ReservaTarjeta(reserva: reserva))
                    .toList(),
              ),
      ),
    );
  }
}
