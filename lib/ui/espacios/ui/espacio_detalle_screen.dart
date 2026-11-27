import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/comentario.dart';
import 'package:reservas_tardo/domain/models/disponibilidad_dia.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/domain/models/franja_disponibilidad.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/formato_precio.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/espacios/view_models/espacio_detalle_view_model.dart';

class EspacioDetalleScreen extends StatefulWidget {
  final String espacioId;
  final EspaciosRepository espaciosRepository;
  final UsuariosRepository usuariosRepository;

  const EspacioDetalleScreen({
    super.key,
    required this.espacioId,
    required this.espaciosRepository,
    required this.usuariosRepository,
  });

  @override
  State<EspacioDetalleScreen> createState() => _EspacioDetalleScreenState();
}

class _EspacioDetalleScreenState extends State<EspacioDetalleScreen> {
  late final EspacioDetalleViewModel _viewModel;
  final PageController _pageController = PageController();
  final TextEditingController _opinionController = TextEditingController();
  int _paginaActual = 0;
  int _puntuacionNueva = 5;

  @override
  void initState() {
    super.initState();
    _viewModel = EspacioDetalleViewModel(
      espaciosRepository: widget.espaciosRepository,
      usuariosRepository: widget.usuariosRepository,
      espacioId: widget.espacioId,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _pageController.dispose();
    _opinionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final espacio = _viewModel.espacio;
        return Scaffold(
          appBar: AppBarTardo(
            titulo: espacio.nombre,
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/explorar');
              }
            },
            onPerfil: () => context.push('/perfil'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _galeria(espacio),
              const SizedBox(height: 16),
              TextoApp(texto: espacio.nombre, tipo: TipoTexto.titulo),
              const SizedBox(height: 8),
              Text(
                '${espacio.ubicacion} · Aforo máximo: ${espacio.aforo}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextoApp(
                texto: espacio.descripcion,
                tipo: TipoTexto.cuerpo,
              ),
              const SizedBox(height: 16),
              _seccion(
                'Actividades admitidas',
                Text(espacio.actividades.join(' · ')),
              ),
              _seccion(
                'Equipamiento incluido',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: espacio.equipamiento
                      .map(
                        (elemento) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.check_circle_outline),
                          title: Text(elemento),
                          dense: true,
                        ),
                      )
                      .toList(),
                ),
              ),
              _seccion(
                'Tarifa',
                Text(
                  '${formatearPrecio(espacio.precioHoraCentimos, espacio.moneda)} / hora',
                ),
              ),
              _seccion(
                'Servicios adicionales',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: espacio.serviciosDisponibles
                      .map(
                        (servicio) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(servicio.nombre),
                          subtitle: Text(servicio.descripcion),
                          trailing: Text(
                            formatearPrecio(
                              servicio.precioCentimos,
                              espacio.moneda,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              _seccion(
                'Horario y condiciones',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(espacio.horario),
                    const SizedBox(height: 4),
                    Text(espacio.condicionesUso),
                  ],
                ),
              ),
              _seccion(
                'Contacto del local',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(espacio.contacto.nombre),
                    Text(espacio.contacto.telefono),
                    Text(espacio.contacto.correo),
                  ],
                ),
              ),
              _seccion(
                'Sitio web',
                Text(espacio.sitioWeb ?? 'Sin sitio web'),
              ),
              _seccion(
                'Disponibilidad de los próximos 7 días',
                Column(
                  children: espacio.disponibilidad
                      .map(_filaDisponibilidad)
                      .toList(),
                ),
              ),
              _opiniones(),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.push(
                  '/reservar?espacioId=${Uri.encodeComponent(espacio.id)}',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.verde,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.event_available),
                label: const Text('Reservar este espacio'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _galeria(Espacio espacio) {
    final imagenes = espacio.imagenesAssets.isEmpty
        ? [espacio.imagenAsset]
        : espacio.imagenesAssets;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: PageView.builder(
            controller: _pageController,
            itemCount: imagenes.length,
            onPageChanged: (pagina) => setState(() => _paginaActual = pagina),
            itemBuilder: (context, index) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(imagenes[index], fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('${_paginaActual + 1} / ${imagenes.length}'),
      ],
    );
  }

  Widget _seccion(String titulo, Widget contenido) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextoApp(texto: titulo, tipo: TipoTexto.subtitulo),
          const SizedBox(height: 8),
          contenido,
        ],
      ),
    );
  }

  Widget _filaDisponibilidad(DisponibilidadDia dia) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_formatearDia(dia.fecha)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: dia.franjas.map(_chipDisponibilidad).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipDisponibilidad(FranjaDisponibilidad franja) {
    final estado = franja.disponible ? 'Disponible' : 'Ocupada';
    return Chip(
      label: Text(
        '${_formatearHora(franja.inicio)}–${_formatearHora(franja.fin)} · $estado',
      ),
      backgroundColor: franja.disponible
          ? AppColors.verde.withValues(alpha: 0.18)
          : Colors.black12,
    );
  }

  Widget _opiniones() {
    final media = _viewModel.puntuacionMedia;
    final opiniones = _viewModel.opiniones;
    return _seccion(
      'Opiniones',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            media == null
                ? 'Sin valoraciones'
                : '${media.toStringAsFixed(1)} / 5 · ${_viewModel.numeroOpiniones} valoraciones',
          ),
          const SizedBox(height: 8),
          ...opiniones.map(_tarjetaOpinion),
          const SizedBox(height: 8),
          TextField(
            controller: _opinionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Escribe una opinión',
              border: OutlineInputBorder(),
            ),
          ),
          DropdownButton<int>(
            value: _puntuacionNueva,
            items: List.generate(
              5,
              (index) => DropdownMenuItem(
                value: index + 1,
                child: Text('${index + 1} estrellas'),
              ),
            ),
            onChanged: (valor) {
              if (valor != null) setState(() => _puntuacionNueva = valor);
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _agregarOpinion,
              child: const Text('Añadir opinión'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaOpinion(Comentario opinion) {
    return Card(
      child: ListTile(
        title: Text('${opinion.autor} · ${opinion.puntuacion}/5'),
        subtitle: Text(
          '${_formatearDia(opinion.fecha)}\n${opinion.texto}',
        ),
        isThreeLine: true,
      ),
    );
  }

  void _agregarOpinion() {
    final agregada = _viewModel.agregarOpinion(
      _opinionController.text,
      _puntuacionNueva,
    );
    if (!agregada) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe una opinión antes de añadirla.')),
      );
      return;
    }
    _opinionController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opinión añadida a esta visita.')),
    );
  }

  String _formatearDia(DateTime fecha) {
    const meses = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
  }

  String _formatearHora(DateTime fecha) =>
      '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
}
