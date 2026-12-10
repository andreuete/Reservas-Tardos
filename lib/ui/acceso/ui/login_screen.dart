import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/ui/acceso/ui/campo_texto.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/boton_grande.dart';
import 'package:reservas_tardo/ui/core/ui/boton.dart';
import 'package:reservas_tardo/ui/acceso/view_models/login_view_model.dart';
import 'package:reservas_tardo/ui/acceso/view_models/sesion_view_model.dart';

class Login extends StatefulWidget {
  final bool mostrarFlecha;
  final String? nombreInicial;
  final String? correoRegistro;
  final String? contrasenaRegistro;
  final bool cuentaCreada;
  final UsuariosRepository usuariosRepository;
  final SesionViewModel? sesionViewModel;

  const Login({
    super.key,
    required this.usuariosRepository,
    this.sesionViewModel,
    this.mostrarFlecha = false,
    this.nombreInicial,
    this.correoRegistro,
    this.contrasenaRegistro,
    this.cuentaCreada = false,
  });

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late final LoginViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _contrasenaController;
  late String _nombreInicial;
  late String _contrasenaInicial;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel(usuariosRepository: widget.usuariosRepository);
    final demo = _viewModel.usuarioDemo;
    _nombreInicial = widget.nombreInicial ?? demo.nombre;
    _contrasenaInicial =
        widget.contrasenaRegistro ??
        (widget.cuentaCreada ? '' : demo.contrasena);
    _nombreController = TextEditingController(text: _nombreInicial);
    _contrasenaController = TextEditingController(text: _contrasenaInicial);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _abandonarFormulario();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF2E8C7),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: widget.mostrarFlecha
              ? BackButton(color: Colors.white, onPressed: _volverAtras)
              : null,
          leadingWidth: widget.mostrarFlecha ? 56 : 0,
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
            if (widget.cuentaCreada) ...[
              const Text(
                'Cuenta creada. Ya puedes iniciar sesión',
                style: TextStyle(color: Color(0xFF28734D)),
              ),
              if (widget.correoRegistro != null)
                Text('Correo registrado: ${widget.correoRegistro}'),
              if (widget.contrasenaRegistro != null)
                const Text('Contraseña registrada'),
              const SizedBox(height: 8),
            ],
            Text(
              'Acceso de demostración para ${_viewModel.usuarioDemo.nombre}.',
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CampoTexto(
                    texto: "Nombre de usuario",
                    controller: _nombreController,
                    tipoTeclado: TextInputType.name,
                    validator: _viewModel.validarNombreUsuario,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CampoTexto(
                    texto: "Contraseña",
                    controller: _contrasenaController,
                    ocultarTexto: true,
                    validator: _viewModel.validarContrasena,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
            if (_viewModel.error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _viewModel.error,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 16),
            BotonGrande(
              texto: "ENTRAR",
              icono: CupertinoIcons.square_arrow_right,
              onPressed: _entrar,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Boton(
                texto: "Limpiar",
                color: const Color(0xFF5C5F93),
                onPressed: _limpiar,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Boton(
                texto: "Explorar espacios",
                color: const Color(0xFF5D9178),
                onPressed: _explorarEspacios,
              ),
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
                  onPressed: _abrirRegistro,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _entrar() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(_viewModel.limpiarError);
      return;
    }

    final nombreUsuario = _nombreController.text.trim();
    final contrasena = _contrasenaController.text;
    final usuario = _viewModel.buscarUsuario(nombreUsuario, contrasena);
    if (!_viewModel.intentarAcceso(nombreUsuario, contrasena)) {
      setState(() {});
      return;
    }
    if (usuario == null) return;

    widget.sesionViewModel?.iniciarSesion(usuario);
    final destino = widget.sesionViewModel?.consumirDestinoPendiente();
    context.go(destino ?? '/explorar');
  }

  bool get _hayCambios =>
      _nombreController.text != _nombreInicial ||
      _contrasenaController.text != _contrasenaInicial;

  Future<bool?> _confirmarAbandono({
    required String titulo,
    required String contenido,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(titulo),
        content: Text(contenido),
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
  }

  Future<void> _navegarAbandonando(VoidCallback navegar) async {
    if (!_hayCambios) {
      navegar();
      return;
    }
    final confirmar = await _confirmarAbandono(
      titulo: 'Abandonar acceso',
      contenido: 'Se perderán los datos introducidos si abandonas el formulario de acceso.',
    );
    if (!mounted || confirmar != true) return;
    navegar();
  }

  Future<void> _abandonarFormulario() async {
    await _navegarAbandonando(() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/explorar');
      }
    });
  }

  Future<void> _volverAtras() async {
    await _navegarAbandonando(() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/registro');
      }
    });
  }

  Future<void> _explorarEspacios() async {
    await _navegarAbandonando(() => context.go('/explorar'));
  }

  Future<void> _abrirRegistro() async {
    await _navegarAbandonando(() => context.push('/registro'));
  }

  Future<void> _limpiar() async {
    _viewModel.limpiarError();
    if (!_hayCambios) {
      _nombreController.clear();
      _contrasenaController.clear();
      setState(() {});
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpiar formulario'),
        content: const Text('Se perderán los datos introducidos en el acceso.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmar != true) return;
    _nombreController.clear();
    _contrasenaController.clear();
    _formKey.currentState?.reset();
    setState(() {});
  }
}
