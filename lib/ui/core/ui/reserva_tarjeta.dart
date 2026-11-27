import 'package:flutter/material.dart';
import 'package:reservas_tardo/domain/models/reserva.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/formato_precio.dart';

class ReservaTarjeta extends StatelessWidget {
  final Reserva reserva;

  const ReservaTarjeta({super.key, required this.reserva});

  String _formatearFecha(DateTime fecha) {
    const meses = [
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
  }

  String _formatearHora(DateTime fecha) =>
      '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';

  String get _estado => switch (reserva.estado) {
    EstadoReserva.confirmada => 'Confirmada',
    EstadoReserva.pendiente => 'Pendiente',
    EstadoReserva.cancelada => 'Cancelada',
  };

  Color get _colorEstado => switch (reserva.estado) {
    EstadoReserva.confirmada => AppColors.verde,
    EstadoReserva.pendiente => AppColors.azul,
    EstadoReserva.cancelada => Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.verde,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reserva.espacio.nombre,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${reserva.actividad} · ${reserva.asistentes} asistentes',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(_estado),
              backgroundColor: _colorEstado,
              labelStyle: const TextStyle(color: Colors.white),
              visualDensity: VisualDensity.compact,
            ),
            Text(
              '${reserva.espacio.ubicacion} · ${_formatearFecha(reserva.inicio)}',
              style: const TextStyle(color: Colors.white),
            ),
            Text(
              '${_formatearHora(reserva.inicio)}–${_formatearHora(reserva.fin)} · ${reserva.duracion.inHours} h',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              reserva.serviciosContratados.isEmpty
                  ? 'Extras: Sin extras'
                  : 'Extras: ${reserva.serviciosContratados.map((servicio) => '${servicio.nombre} (${formatearPrecio(servicio.precioCentimos, reserva.moneda)})').join(', ')}',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Contacto: ${reserva.espacio.contacto.nombre} · ${reserva.espacio.contacto.telefono}',
              style: const TextStyle(color: Colors.white),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total: ${formatearPrecio(reserva.precioTotalCentimos, reserva.moneda)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
