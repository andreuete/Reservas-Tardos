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
          body: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SizedBox(
                width: constraints.maxWidth > 1000 ? 980 : constraints.maxWidth,
                height: constraints.maxHeight,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    _galeria(espacio),
                    const SizedBox(height: 22),
                    Text(
                      espacio.nombre,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _etiqueta(
                          Icons.location_on_outlined,
                          espacio.ubicacion,
                        ),
                        _etiqueta(
                          Icons.people_alt_outlined,
                          'Hasta ${espacio.aforo} personas',
                        ),
                        _etiqueta(
                          Icons.payments_outlined,
                          '${formatearPrecio(espacio.precioHoraCentimos, espacio.moneda)} / hora',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      espacio.descripcion,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    _seccion(
                      'Actividades admitidas',
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: espacio.actividades
                            .map((actividad) => Chip(label: Text(actividad)))
                            .toList(),
                      ),
                    ),
                    _seccion(
                      'Equipamiento incluido',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: espacio.equipamiento
                            .map(
                              (elemento) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.check_circle_outline,
                                  color: AppColors.verde,
                                ),
                                title: Text(elemento),
                                dense: true,
                              ),
                            )
                            .toList(),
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
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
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
                          _lineaDetalle(Icons.schedule, espacio.horario),
                          const SizedBox(height: 10),
                          Text(espacio.condicionesUso),
                        ],
                      ),
                    ),
                    _seccion(
                      'Contacto del local',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _lineaDetalle(
                            Icons.storefront_outlined,
                            espacio.contacto.nombre,
                          ),
                          _lineaDetalle(
                            Icons.phone_outlined,
                            espacio.contacto.telefono,
                          ),
                          _lineaDetalle(
                            Icons.mail_outline,
                            espacio.contacto.correo,
                          ),
                        ],
                      ),
                    ),
                    if (espacio.sitioWeb != null)
                      _seccion(
                        'Sitio web',
                        _lineaDetalle(Icons.language, espacio.sitioWeb!),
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
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.go(
                      '/espacios/${Uri.encodeComponent(espacio.id)}/reservar',
                    ),
                    icon: const Icon(Icons.event_available),
                    label: const Text('Reservar este espacio'),
                  ),
                ),
              ),
            ),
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
            itemBuilder: (context, index) {
              final image = ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  imagenes[index],
                  fit: BoxFit.cover,
                  semanticLabel: 'Imagen ${index + 1} de ${espacio.nombre}',
                ),
              );
              return index == 0
                  ? Hero(tag: 'espacio-${espacio.id}', child: image)
                  : image;
            },
          ),
        ),
        const SizedBox(height: 8),
        Text('${_paginaActual + 1} / ${imagenes.length}'),
      ],
    );
  }

  Widget _seccion(String titulo, Widget contenido) {
    return Card(
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            contenido,
          ],
        ),
      ),
    );
  }

  Widget _etiqueta(IconData icono, String texto) {
    return Chip(
      avatar: Icon(icono, size: 17, color: AppColors.verdeOscuro),
      label: Text(texto),
    );
  }

  Widget _lineaDetalle(IconData icono, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 19, color: AppColors.verde),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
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
        subtitle: Text('${_formatearDia(opinion.fecha)}\n${opinion.texto}'),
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
