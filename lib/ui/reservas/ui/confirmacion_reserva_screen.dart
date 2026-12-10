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
        appBar: AppBarTardo(titulo: 'Confirmar reserva', onBack: _volverAtras),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _viewModel.confirmada
                  ? '¡Reserva confirmada!'
                  : 'Revisa los datos antes de confirmar',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'El importe se calcula con la tarifa del espacio, la duración y los extras seleccionados.',
            ),
            const SizedBox(height: 12),
            ReservaTarjeta(reserva: _viewModel.reservaMostrada),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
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
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Volver a editar'),
              ),
            ],
            if (_viewModel.error.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _viewModel.error,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _viewModel.confirmada
                  ? () => context.go('/mis-reservas')
                  : _confirmar,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.verde,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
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
          ],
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
