import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/ui/acceso/ui/campo_texto.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/boton_grande.dart';
import 'package:reservas_tardo/ui/core/ui/boton.dart';
import 'package:reservas_tardo/ui/acceso/view_models/login_view_model.dart';

class Login extends StatelessWidget {
  final bool mostrarFlecha;
  final UsuariosRepository usuariosRepository;

  const Login({
    super.key,
    required this.usuariosRepository,
    this.mostrarFlecha = false,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = LoginViewModel(usuariosRepository: usuariosRepository);
    return Scaffold(
      backgroundColor: const Color(0xFFF2E8C7),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: mostrarFlecha
            ? BackButton(
                color: Colors.white,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/registro');
                  }
                },
              )
            : null,
        leadingWidth: mostrarFlecha ? 56 : 0,
        title: const Text("Reservas Tardos · Login"),
        titleTextStyle: TextStyle(
          fontSize: 18,
          color: Colors.white,
          fontFamily: "PlayfairDisplay",
          fontStyle: FontStyle.italic,
        ),
        backgroundColor: Color.fromARGB(255, 18, 11, 11),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Image.asset(
              'assets/images/ejemplo_sala.png',
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 6),

          const TextoApp(texto: "Iniciar sesión", tipo: TipoTexto.titulo),
          const SizedBox(height: 24),
          Text(
            'Acceso de demostración para ${viewModel.usuarioDemo.nombre} (${viewModel.usuarioDemo.correo}).',
          ),
          const SizedBox(height: 16),

          // Campo de Correo acortado y a la izquierda
          CampoTexto(
            texto: "Correo electrónico",
            tipoTeclado: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          // Campo de Contraseña acortado y a la izquierda
          CampoTexto(texto: "Contraseña", ocultarTexto: true),

          const SizedBox(height: 16),

          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              BotonGrande(
                texto: "ENTRAR",
                icono: CupertinoIcons.square_arrow_right,
                onPressed: () {
                  context.go('/explorar');
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            "¿Todavía no estás registrado?",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 170.0,
              height: 33.0,
              child: Boton(
                texto: "Crear cuenta",
                color: Color(0xFFA753AD),
                onPressed: () {
                  context.push('/registro');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
