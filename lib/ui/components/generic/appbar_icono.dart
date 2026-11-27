import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppbarIcono extends StatelessWidget implements PreferredSizeWidget {
  final String nombrePagina;
  final bool icono;
  final String fallbackRoute;

  const AppbarIcono({
    super.key,
    required this.nombrePagina,
    this.icono = true,
    this.fallbackRoute = '/explorar',
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(nombrePagina),
      titleTextStyle: TextStyle(
        fontSize: 18,
        color: Colors.white,
        fontFamily: "PlayfairDisplay",
        fontStyle: FontStyle.italic,
      ),
      backgroundColor: Color.fromARGB(255, 18, 11, 11),
      leading: BackButton(
        color: Colors.white,
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(fallbackRoute);
          }
        },
      ),
      actions: icono
          ? [
              IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white),
                onPressed: () => context.push('/perfil'),
              ),
            ]
          : null,

      // elevation: 0,
    );
  }
}
