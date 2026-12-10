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
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.superficieSuave,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${reserva.inicio.day}',
                        style: const TextStyle(
                          color: AppColors.verdeOscuro,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _formatearFecha(reserva.inicio).split(' ').elementAt(1),
                        style: const TextStyle(
                          color: AppColors.verdeOscuro,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reserva.espacio.nombre,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontFamily: 'PlayfairDisplay'),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${reserva.espacio.ubicacion} · ${reserva.actividad}',
                        style: const TextStyle(
                          color: AppColors.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.circle, size: 10, color: _colorEstado),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.fondo,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    color: AppColors.verdeOscuro,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_formatearHora(reserva.inicio)}–${_formatearHora(reserva.fin)} · ${reserva.duracion.inHours} h · ${reserva.asistentes} asistentes',
                      style: const TextStyle(
                        color: AppColors.verdeOscuro,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(_estado),
                    backgroundColor: _colorEstado.withValues(alpha: 0.14),
                    labelStyle: TextStyle(
                      color: _colorEstado,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              reserva.serviciosContratados.isEmpty
                  ? 'Sin extras seleccionados'
                  : 'Extras: ${reserva.serviciosContratados.map((servicio) => '${servicio.nombre} (${formatearPrecio(servicio.precioCentimos, reserva.moneda)})').join(', ')}',
              style: const TextStyle(color: AppColors.textoSecundario),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: AppColors.textoSecundario,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Contacto: ${reserva.espacio.contacto.nombre} · ${reserva.espacio.contacto.telefono}',
                    style: const TextStyle(
                      color: AppColors.textoSecundario,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: TextStyle(color: AppColors.textoSecundario),
                ),
                Text(
                  formatearPrecio(reserva.precioTotalCentimos, reserva.moneda),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: AppColors.verdeOscuro),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
