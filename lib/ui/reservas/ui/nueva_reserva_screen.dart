import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/formato_precio.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/reservas/view_models/nueva_reserva_view_model.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class NuevaReservaScreen extends StatefulWidget {
  final EspaciosRepository espaciosRepository;
  final UsuariosRepository usuariosRepository;
  final SesionViewModel? sesionViewModel;
  final String? espacioInicialId;

  const NuevaReservaScreen({
    super.key,
    required this.espaciosRepository,
    required this.usuariosRepository,
    this.sesionViewModel,
    this.espacioInicialId,
  });

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  late final NuevaReservaViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fechaInicioController;
  late final TextEditingController _horaInicioController;
  late final TextEditingController _fechaFinController;
  late final TextEditingController _horaFinController;

  @override
  void initState() {
    super.initState();
    widget.sesionViewModel?.marcarBorradorActivo();
    _viewModel = NuevaReservaViewModel(
      espaciosRepository: widget.espaciosRepository,
      usuario:
          widget.sesionViewModel?.usuarioActual ??
          widget.usuariosRepository.obtenerUsuarioDemo(),
      espacioInicialId: widget.espacioInicialId,
    );
    _fechaInicioController = TextEditingController();
    _horaInicioController = TextEditingController();
    _fechaFinController = TextEditingController();
    _horaFinController = TextEditingController();
    _sincronizarControladores();
    widget.sesionViewModel?.registrarLimpiadorBorrador(_restablecerBorrador);
  }

  @override
  void dispose() {
    widget.sesionViewModel?.liberarLimpiadorBorrador();
    _fechaInicioController.dispose();
    _horaInicioController.dispose();
    _fechaFinController.dispose();
    _horaFinController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final espacio = _viewModel.espacioSeleccionado;
        _sincronizarControladores();
        return PopScope(
          canPop: !_viewModel.hayCambios,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            await _abandonarFormulario();
          },
          child: Scaffold(
            appBar: AppBarTardo(
              titulo: 'Nueva reserva',
              onBack: _volverAlDetalle,
              onPerfil: () =>
                  _abandonarNavegacion(() => context.push('/perfil')),
            ),
            body: LayoutBuilder(
              builder: (context, constraints) => Center(
                child: SizedBox(
                  width: constraints.maxWidth > 1000
                      ? 820
                      : constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                      children: [
                        Text(
                          'Personaliza tu reserva',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Elige los detalles de tu próximo evento.',
                          style: TextStyle(color: AppColors.textoSecundario),
                        ),
                        const SizedBox(height: 18),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _tituloSeccion(
                                  'Espacio seleccionado',
                                  Icons.place_outlined,
                                ),
                                const SizedBox(height: 12),
                                _selectorEspacio(espacio),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _tituloSeccion(
                                  'Tu evento',
                                  Icons.celebration_outlined,
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  key: ValueKey(
                                    _viewModel.actividadSeleccionada,
                                  ),
                                  initialValue:
                                      _viewModel.actividadSeleccionada,
                                  decoration: const InputDecoration(
                                    labelText: 'Actividad admitida',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: _viewModel.actividades
                                      .map(
                                        (actividad) => DropdownMenuItem(
                                          value: actividad,
                                          child: Text(actividad),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (actividad) {
                                    if (actividad != null) {
                                      _viewModel.seleccionarActividad(
                                        actividad,
                                      );
                                    }
                                  },
                                  validator: (actividad) =>
                                      actividad == null ||
                                          !_viewModel.actividades.contains(
                                            actividad,
                                          )
                                      ? 'Selecciona una actividad admitida.'
                                      : null,
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<int>(
                                  key: ValueKey(_viewModel.asistentes),
                                  initialValue: _viewModel.asistentes,
                                  decoration: const InputDecoration(
                                    labelText: 'Número de asistentes',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: List.generate(
                                    espacio.aforo,
                                    (index) => DropdownMenuItem(
                                      value: index + 1,
                                      child: Text('${index + 1}'),
                                    ),
                                  ),
                                  onChanged: (asistentes) {
                                    if (asistentes != null) {
                                      _viewModel.seleccionarAsistentes(
                                        asistentes,
                                      );
                                    }
                                  },
                                  validator: (asistentes) =>
                                      asistentes == null ||
                                          asistentes < 1 ||
                                          asistentes > espacio.aforo
                                      ? 'Selecciona un número de asistentes válido.'
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _tituloSeccion(
                                  'Fecha y hora',
                                  Icons.event_outlined,
                                ),
                                const SizedBox(height: 14),
                                _selectorFechaHora(
                                  etiqueta: 'Inicio',
                                  fecha: _viewModel.inicio,
                                  controladorFecha: _fechaInicioController,
                                  controladorHora: _horaInicioController,
                                  seleccionarDia: () =>
                                      _seleccionarDia(esInicio: true),
                                  seleccionarHora: () =>
                                      _seleccionarHora(esInicio: true),
                                ),
                                const SizedBox(height: 14),
                                _selectorFechaHora(
                                  etiqueta: 'Fin',
                                  fecha: _viewModel.fin,
                                  controladorFecha: _fechaFinController,
                                  controladorHora: _horaFinController,
                                  seleccionarDia: () =>
                                      _seleccionarDia(esInicio: false),
                                  seleccionarHora: () =>
                                      _seleccionarHora(esInicio: false),
                                ),
                                if (_viewModel.mensajeHorario.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      _viewModel.mensajeHorario,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _tituloSeccion(
                                  'Servicios adicionales',
                                  Icons.add_circle_outline,
                                ),
                                const SizedBox(height: 8),
                                if (espacio.serviciosDisponibles.isEmpty)
                                  const Text('Este espacio no ofrece extras.')
                                else
                                  ...espacio.serviciosDisponibles.map(
                                    (servicio) => CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      value: _viewModel.extrasSeleccionados
                                          .contains(servicio.id),
                                      title: Text(servicio.nombre),
                                      subtitle: Text(
                                        '${servicio.descripcion}\n${formatearPrecio(servicio.precioCentimos, espacio.moneda)} por reserva',
                                      ),
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      onChanged: (_) =>
                                          _viewModel.alternarExtra(servicio.id),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _resumenPrecio(),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _limpiar,
                                icon: const Icon(
                                  Icons.cleaning_services_outlined,
                                ),
                                label: const Text('Limpiar'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _volverAlDetalle,
                                icon: const Icon(Icons.arrow_back),
                                label: const Text('Volver'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: _continuar,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.verde,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Continuar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _selectorEspacio(Espacio espacio) {
    return DropdownButtonFormField<Espacio>(
      key: ValueKey(espacio.id),
      initialValue: espacio,
      decoration: const InputDecoration(
        labelText: 'Espacio',
        border: OutlineInputBorder(),
      ),
      isExpanded: true,
      items: _viewModel.espacios
          .map(
            (elemento) => DropdownMenuItem(
              value: elemento,
              child: Text(elemento.nombre, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (seleccionado) {
        if (seleccionado != null) {
          _viewModel.seleccionarEspacio(seleccionado.id);
        }
      },
    );
  }

  Widget _tituloSeccion(String titulo, IconData icono) {
    return Row(
      children: [
        Icon(icono, color: AppColors.verde, size: 21),
        const SizedBox(width: 9),
        Text(titulo, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  Widget _selectorFechaHora({
    required String etiqueta,
    required DateTime fecha,
    required TextEditingController controladorFecha,
    required TextEditingController controladorHora,
    required VoidCallback seleccionarDia,
    required VoidCallback seleccionarHora,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: seleccionarDia,
              icon: const Icon(Icons.calendar_today),
              label: Text(controladorFecha.text),
            ),
            OutlinedButton.icon(
              onPressed: seleccionarHora,
              icon: const Icon(Icons.schedule),
              label: Text(controladorHora.text),
            ),
          ],
        ),
      ],
    );
  }

  Widget _resumenPrecio() {
    final espacio = _viewModel.espacioSeleccionado;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextoApp(texto: 'Desglose', tipo: TipoTexto.subtitulo),
            const SizedBox(height: 8),
            _filaPrecio('Duración', '${_viewModel.duracion.inMinutes / 60} h'),
            _filaPrecio(
              'Tarifa por hora',
              formatearPrecio(_viewModel.precioHoraCentimos, espacio.moneda),
            ),
            _filaPrecio(
              'Subtotal del espacio',
              formatearPrecio(
                _viewModel.subtotalEspacioCentimos,
                espacio.moneda,
              ),
            ),
            _filaPrecio(
              'Subtotal de extras',
              formatearPrecio(
                _viewModel.subtotalExtrasCentimos,
                espacio.moneda,
              ),
            ),
            const Divider(),
            _filaPrecio(
              'Total',
              formatearPrecio(_viewModel.precioTotalCentimos, espacio.moneda),
              negrita: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaPrecio(String etiqueta, String valor, {bool negrita = false}) {
    final estilo = TextStyle(
      fontWeight: negrita ? FontWeight.bold : FontWeight.normal,
      fontSize: negrita ? 18 : 15,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta, style: estilo)),
          Text(valor, style: estilo),
        ],
      ),
    );
  }

  void _sincronizarControladores() {
    _establecerTexto(_fechaInicioController, _formatearDia(_viewModel.inicio));
    _establecerTexto(_horaInicioController, _formatearHora(_viewModel.inicio));
    _establecerTexto(_fechaFinController, _formatearDia(_viewModel.fin));
    _establecerTexto(_horaFinController, _formatearHora(_viewModel.fin));
    widget.sesionViewModel?.marcarBorradorModificado(_viewModel.hayCambios);
  }

  void _establecerTexto(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  Future<void> _limpiar() async {
    if (!_viewModel.hayCambios) {
      _viewModel.limpiar();
      _formKey.currentState?.reset();
      _sincronizarControladores();
      return;
    }

    final confirmar = await _confirmarAbandono(
      titulo: 'Limpiar reserva',
      contenido: 'Se perderán los cambios introducidos y se restaurarán los datos iniciales de la reserva.',
      accion: 'Limpiar',
    );
    if (!mounted || confirmar != true) return;
    _viewModel.limpiar();
    _formKey.currentState?.reset();
    _sincronizarControladores();
  }

  void _restablecerBorrador() {
    _viewModel.limpiar();
    if (!mounted) return;
    _formKey.currentState?.reset();
    _sincronizarControladores();
  }

  Future<void> _volverAlDetalle() async {
    await _abandonarNavegacion(
      () => context.go(
        '/espacios/${Uri.encodeComponent(_viewModel.espacioSeleccionado.id)}',
      ),
    );
  }

  Future<void> _abandonarFormulario() async {
    if (!_viewModel.hayCambios) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/explorar');
      }
      return;
    }
    await _abandonarNavegacion(
      () => context.canPop() ? context.pop() : context.go('/explorar'),
    );
  }

  Future<void> _abandonarNavegacion(VoidCallback navegar) async {
    if (!_viewModel.hayCambios) {
      navegar();
      return;
    }
    final confirmar = await _confirmarAbandono(
      titulo: 'Abandonar reserva',
      contenido: 'Se perderán los cambios actuales de la reserva si sales de este formulario.',
      accion: 'Abandonar',
    );
    if (!mounted || confirmar != true) return;
    widget.sesionViewModel?.limpiarBorradores();
    navegar();
  }

  Future<bool?> _confirmarAbandono({
    required String titulo,
    required String contenido,
    required String accion,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(titulo),
        content: Text(contenido),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(accion),
          ),
        ],
      ),
    );
  }

  void _continuar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_viewModel.puedeConfirmar) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.mensajeHorario.isNotEmpty
                ? _viewModel.mensajeHorario
                : 'Revisa los datos de la reserva.',
          ),
        ),
      );
      return;
    }

    context.push(
      '/espacios/${Uri.encodeComponent(_viewModel.espacioSeleccionado.id)}/reservar/revision',
      extra: _viewModel.crearReserva(),
    );
  }

  Future<void> _seleccionarDia({required bool esInicio}) async {
    final hoy = DateTime.now();
    final inicio = _viewModel.inicio;
    final ultimoDia = DateTime(hoy.year, hoy.month, hoy.day + 6);
    final primerDia = esInicio
        ? DateTime(hoy.year, hoy.month, hoy.day)
        : DateTime(inicio.year, inicio.month, inicio.day);
    final actual = esInicio ? _viewModel.inicio : _viewModel.fin;
    final inicial = actual.isBefore(primerDia) ? primerDia : actual;

    final fecha = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: primerDia,
      lastDate: ultimoDia,
    );
    if (!mounted || fecha == null) return;
    if (esInicio) {
      _viewModel.seleccionarDiaInicio(fecha);
    } else {
      _viewModel.seleccionarDiaFin(fecha);
    }
  }

  Future<void> _seleccionarHora({required bool esInicio}) async {
    final fecha = esInicio ? _viewModel.inicio : _viewModel.fin;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(fecha),
    );
    if (!mounted || hora == null) return;
    if (esInicio) {
      _viewModel.seleccionarHoraInicio(hora);
    } else {
      _viewModel.seleccionarHoraFin(hora);
    }
  }

  String _formatearDia(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  String _formatearHora(DateTime fecha) =>
      '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
}
