import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

class MainNavigation extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final SesionViewModel? sesionViewModel;

  const MainNavigation({
    super.key,
    required this.navigationShell,
    this.sesionViewModel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _cambiarSeccion(context, index),
        backgroundColor: AppColors.superficie,
        indicatorColor: AppColors.superficieSuave,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Reservar',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Mis reservas',
          ),
        ],
      ),
    );
  }

  Future<void> _cambiarSeccion(BuildContext context, int index) async {
    if (index == navigationShell.currentIndex) {
      navigationShell.goBranch(index, initialLocation: true);
      return;
    }

    final sesion = sesionViewModel;
    if (sesion?.hayBorradorModificado == true) {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Cambiar de sección'),
          content: const Text(
            'Se perderán los cambios actuales de la reserva si abandonas este formulario.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Abandonar'),
            ),
          ],
        ),
      );
      if (confirmar != true) return;
      sesion?.limpiarBorradores();
    }

    navigationShell.goBranch(index);
  }
}
