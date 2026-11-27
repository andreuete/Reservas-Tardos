import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/espacio_tarjeta.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/espacios/view_models/espacios_view_model.dart';

class EspaciosScreen extends StatefulWidget {
  final EspaciosRepository espaciosRepository;

  const EspaciosScreen({super.key, required this.espaciosRepository});

  @override
  State<EspaciosScreen> createState() => _EspaciosScreenState();
}

class _EspaciosScreenState extends State<EspaciosScreen> {
  late final EspaciosViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EspaciosViewModel(
      espaciosRepository: widget.espaciosRepository,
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
          titulo: 'Reservas Tardos',
          onPerfil: () => context.push('/perfil'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const TextoApp(
              texto: 'Tu próximo espacio, más cerca',
              tipo: TipoTexto.titulo,
            ),
            const SizedBox(height: 8),
            const TextoApp(
              texto: 'Escoge entre nuestras salas disponibles',
              tipo: TipoTexto.descripcion,
            ),
            const SizedBox(height: 8),
            ..._viewModel.espacios.map(
              (espacio) => EspacioTarjeta(
                espacio: espacio,
                onTap: () => context.push('/espacios/${espacio.id}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
