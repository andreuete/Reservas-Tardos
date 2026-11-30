import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/ui/core/ui/app_bar_tardo.dart';

class RutaNoEncontradaScreen extends StatelessWidget {
  const RutaNoEncontradaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarTardo(
        titulo: 'Página no encontrada',
        onBack: () =>
            context.canPop() ? context.pop() : context.go('/explorar'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/pimiento-sorpresa.jpeg',
                width: 220,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              const Text(
                'La página solicitada no existe.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/explorar'),
                child: const Text('Volver al catálogo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EspacioNoEncontradoScreen extends StatelessWidget {
  const EspacioNoEncontradoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _MensajeRutaScreen(
      titulo: 'Espacio no encontrado',
      mensaje: 'No existe un espacio con el identificador solicitado.',
      onCatalogo: () => context.go('/explorar'),
    );
  }
}

class ReservaNoDisponibleScreen extends StatelessWidget {
  const ReservaNoDisponibleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _MensajeRutaScreen(
      titulo: 'Reserva no disponible',
      mensaje: 'La reserva no existe o no pertenece a la cuenta que tiene la sesión iniciada.',
      onCatalogo: () => context.go('/mis-reservas'),
    );
  }
}

class _MensajeRutaScreen extends StatelessWidget {
  final String titulo;
  final String mensaje;
  final VoidCallback onCatalogo;

  const _MensajeRutaScreen({
    required this.titulo,
    required this.mensaje,
    required this.onCatalogo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarTardo(titulo: titulo),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(mensaje, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onCatalogo,
                child: Text(
                  titulo == 'Reserva no disponible'
                      ? 'Ir a mis reservas'
                      : 'Volver al catálogo',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
