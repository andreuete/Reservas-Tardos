import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/ui/acceso/ui/campo_texto.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/boton_grande.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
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
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: widget.mostrarFlecha
              ? BackButton(onPressed: _volverAtras)
              : null,
          leadingWidth: widget.mostrarFlecha ? 56 : 0,
          title: const Text('Reservas Tardos'),
          toolbarHeight: 68,
          backgroundColor: AppColors.fondo,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth < 540 ? constraints.maxWidth : 540,
              height: constraints.maxHeight,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        Image.asset(
                          'assets/images/ejemplo_sala.png',
                          width: double.infinity,
                          height: constraints.maxHeight > 700 ? 220 : 150,
                          fit: BoxFit.cover,
                          semanticLabel: 'Sala de eventos reservable',
                        ),
                        const Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xCC17291F)],
                              ),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'Haz sitio para lo extraordinario.',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'PlayfairDisplay',
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const TextoApp(
                    texto: 'Iniciar sesión',
                    tipo: TipoTexto.titulo,
                  ),
                  const SizedBox(height: 6),
                  const TextoApp(
                    texto:
                        'Qué bueno verte. Accede para seguir con tus planes.',
                    tipo: TipoTexto.descripcion,
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.cuentaCreada) ...[
                            _avisoCuentaCreada(),
                            const SizedBox(height: 16),
                          ],
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.superficieSuave,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  color: AppColors.verdeOscuro,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Prueba la cuenta de demostración: ${_viewModel.usuarioDemo.nombre}.',
                                    style: const TextStyle(
                                      color: AppColors.verdeOscuro,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CampoTexto(
                                  texto: 'Nombre de usuario',
                                  controller: _nombreController,
                                  tipoTeclado: TextInputType.name,
                                  icono: Icons.person_outline,
                                  validator: _viewModel.validarNombreUsuario,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 14),
                                CampoTexto(
                                  texto: 'Contraseña',
                                  controller: _contrasenaController,
                                  ocultarTexto: true,
                                  icono: Icons.lock_outline,
                                  validator: _viewModel.validarContrasena,
                                  textInputAction: TextInputAction.done,
                                ),
                              ],
                            ),
                          ),
                          if (_viewModel.error.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _viewModel.error,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _limpiar,
                                  child: const Text('Limpiar'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextButton(
                                  onPressed: _explorarEspacios,
                                  child: const Text('Explorar espacios'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      '¿Todavía no estás registrado?',
                      style: TextStyle(color: AppColors.textoSecundario),
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: _abrirRegistro,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Crear cuenta'),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SizedBox(
                width: double.infinity,
                child: BotonGrande(
                  texto: 'ENTRAR',
                  icono: CupertinoIcons.square_arrow_right,
                  onPressed: _entrar,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avisoCuentaCreada() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F1E8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppColors.verdeOscuro),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cuenta creada. Ya puedes iniciar sesión',
                  style: TextStyle(
                    color: AppColors.verdeOscuro,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (widget.correoRegistro != null) ...[
            const SizedBox(height: 6),
            Text('Correo registrado: ${widget.correoRegistro}'),
          ],
          if (widget.contrasenaRegistro != null)
            const Text('Contraseña registrada'),
        ],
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
