import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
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
        body: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth > 1000
                ? 980.0
                : constraints.maxWidth;
            return Center(
              child: SizedBox(
                width: ancho,
                height: constraints.maxHeight,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  children: [
                    _hero(context),
                    const SizedBox(height: 34),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextoApp(
                                texto: 'Espacios para reunirse',
                                tipo: TipoTexto.subtitulo,
                              ),
                              SizedBox(height: 4),
                              TextoApp(
                                texto: 'Encuentra el lugar perfecto para tu próxima ocasión.',
                                tipo: TipoTexto.descripcion,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          avatar: const Icon(Icons.place_outlined, size: 17),
                          label: Text('${_viewModel.espacios.length} espacios'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
          },
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compacto = constraints.maxWidth < 480;
        return ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            alignment: Alignment.bottomLeft,
            children: [
              Image.asset(
                'assets/images/ejemplo_sala.png',
                height: compacto ? 250 : 300,
                width: double.infinity,
                fit: BoxFit.cover,
                semanticLabel: 'Interior de un espacio para eventos',
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x301A2D23), Color(0xE61A2D23)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compacto ? 20 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.verdeOscuro.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'ESPACIOS CON CARÁCTER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      compacto
                          ? 'Espacios únicos.\nMomentos memorables.'
                          : 'Momentos que merecen\nun lugar especial.',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'PlayfairDisplay',
                        fontSize: compacto ? 30 : 38,
                        fontWeight: FontWeight.w700,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Explora, elige y reserva en unos pocos pasos.',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
