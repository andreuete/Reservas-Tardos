import 'package:flutter/material.dart';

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
          : BackButton(color: Colors.white, onPressed: onBack),
      title: Text(titulo),
      titleTextStyle: const TextStyle(
        fontSize: 18,
        color: Colors.white,
        fontFamily: "PlayfairDisplay",
        fontStyle: FontStyle.italic,
      ),
      backgroundColor: const Color(0xFF120B0B),
      actions: onPerfil != null
          ? [
              IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white),
                tooltip: 'Perfil',
                onPressed: onPerfil,
              ),
            ]
          : null,
    );
  }
}
