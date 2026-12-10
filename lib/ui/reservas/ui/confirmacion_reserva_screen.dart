import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
import 'package:reservas_tardo/data/repositories/espacios_repository.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/formato_precio.dart';
import 'package:reservas_tardo/ui/core/ui/reserva_tarjeta.dart';
import 'package:reservas_tardo/ui/reservas/view_models/confirmacion_reserva_view_model.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class ConfirmacionReservaScreen extends StatefulWidget {
  final Reserva reserva;
  final ReservasRepository reservasRepository;
  final EspaciosRepository? espaciosRepository;
  final SesionViewModel? sesionViewModel;

  const ConfirmacionReservaScreen({
    super.key,
    required this.reserva,
    required this.reservasRepository,
    this.espaciosRepository,
    this.sesionViewModel,
  });

  @override
  State<ConfirmacionReservaScreen> createState() =>
      _ConfirmacionReservaScreenState();
}

class _ConfirmacionReservaScreenState extends State<ConfirmacionReservaScreen> {
  late final ConfirmacionReservaViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConfirmacionReservaViewModel(
      reserva: widget.reserva,
      reservasRepository: widget.reservasRepository,
      espaciosRepository: widget.espaciosRepository,
      sesionViewModel: widget.sesionViewModel,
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
          titulo: 'Revisión de reserva',
          onBack: _volverAtras,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth > 1000 ? 800 : constraints.maxWidth,
              height: constraints.maxHeight,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                children: [
                  if (_viewModel.confirmada)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F1E8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: AppColors.verdeOscuro,
                            size: 30,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '¡Reserva confirmada!',
                              style: TextStyle(
                                color: AppColors.verdeOscuro,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    const Text(
                      'RESERVA',
                      style: TextStyle(
                        color: AppColors.verde,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Revisa los datos antes de confirmar',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'El importe se calcula con la tarifa del espacio, la duración y los extras seleccionados.',
                    style: TextStyle(color: AppColors.textoSecundario),
                  ),
                  const SizedBox(height: 18),
                  ReservaTarjeta(reserva: _viewModel.reservaMostrada),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Desglose del importe',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          _filaDesglose(
                            'Duración',
                            '${widget.reserva.duracion.inMinutes / 60} h',
                          ),
                          _filaDesglose(
                            'Tarifa por hora',
                            formatearPrecio(
                              widget.reserva.tarifaHoraCentimos,
                              widget.reserva.moneda,
                            ),
                          ),
                          _filaDesglose(
                            'Subtotal del espacio',
                            formatearPrecio(
                              widget.reserva.subtotalEspacioCentimos,
                              widget.reserva.moneda,
                            ),
                          ),
                          _filaDesglose(
                            'Subtotal de extras',
                            formatearPrecio(
                              widget.reserva.subtotalServiciosCentimos,
                              widget.reserva.moneda,
                            ),
                          ),
                          const Divider(),
                          _filaDesglose(
                            'Total',
                            formatearPrecio(
                              widget.reserva.precioTotalCentimos,
                              widget.reserva.moneda,
                            ),
                            negrita: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!_viewModel.confirmada) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Volver a editar'),
                    ),
                  ],
                  if (_viewModel.error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _viewModel.error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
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
              constraints: const BoxConstraints(maxWidth: 680),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _viewModel.confirmada
                      ? () => context.go('/mis-reservas')
                      : _confirmar,
                  icon: Icon(
                    _viewModel.confirmada
                        ? Icons.calendar_month
                        : Icons.check_circle_outline,
                  ),
                  label: Text(
                    _viewModel.confirmada
                        ? 'Ver mis reservas'
                        : 'Confirmar reserva',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmar() {
    if (_viewModel.confirmar()) {
      context.go('/reservas/${Uri.encodeComponent(widget.reserva.id)}');
    }
  }

  void _volverAtras() {
    if (_viewModel.confirmada) {
      context.go('/reservas/${Uri.encodeComponent(widget.reserva.id)}');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        '/espacios/${Uri.encodeComponent(widget.reserva.espacio.id)}/reservar',
      );
    }
  }

  Widget _filaDesglose(String etiqueta, String valor, {bool negrita = false}) {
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
}
