import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/reservas_repository.dart';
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
  final SesionViewModel? sesionViewModel;

  const ConfirmacionReservaScreen({
    super.key,
    required this.reserva,
    required this.reservasRepository,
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
          titulo: 'Confirmar reserva',
          onBack: () => context.pop(),
        ),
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
              child: ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text('Total de la reserva'),
                trailing: Text(
                  formatearPrecio(
                    widget.reserva.precioTotalCentimos,
                    widget.reserva.moneda,
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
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
    _viewModel.confirmar();
    if (_viewModel.confirmada) {
      context.go('/reservas/${Uri.encodeComponent(widget.reserva.id)}');
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('La reserva se ha confirmado.')),
    );
  }
}
