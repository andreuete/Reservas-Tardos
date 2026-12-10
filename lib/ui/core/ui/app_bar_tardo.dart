import 'package:flutter/material.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

class AppBarTardo extends StatelessWidget implements PreferredSizeWidget {
  final String titulo;
  final VoidCallback? onBack;
  final VoidCallback? onPerfil;

  const AppBarTardo({
    super.key,
    required this.titulo,
    this.onBack,
    this.onPerfil,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: onBack != null,
      leading: onBack == null
          ? null
          : BackButton(color: AppColors.texto, onPressed: onBack),
      title: Text(
        titulo,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontFamily: 'PlayfairDisplay',
          fontWeight: FontWeight.w700,
        ),
      ),
      toolbarHeight: 68,
      backgroundColor: AppColors.fondo,
      actions: onPerfil != null
          ? [
              IconButton(
                icon: const Icon(Icons.account_circle_outlined),
                tooltip: 'Perfil',
                onPressed: onPerfil,
              ),
            ]
          : null,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.borde),
      ),
    );
  }
}
