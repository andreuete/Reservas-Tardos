import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/ui/acceso/ui/campo_texto.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/boton_grande.dart';
import 'package:flutter/cupertino.dart';
import 'package:reservas_tardo/ui/acceso/view_models/registro_view_model.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

class Register extends StatefulWidget {
  final UsuariosRepository usuariosRepository;

  const Register({super.key, required this.usuariosRepository});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  late final RegistroViewModel _viewModel;
  late final TextEditingController _nombreController;
  late final TextEditingController _correoController;
  late final TextEditingController _contrasenaController;
  late final TextEditingController _confirmacionController;
  bool _enviando = false;
  bool _condicionesAceptadas = false;

  @override
  void initState() {
    super.initState();
    _viewModel = RegistroViewModel(
      usuariosRepository: widget.usuariosRepository,
    );
    _nombreController = TextEditingController();
    _correoController = TextEditingController();
    _contrasenaController = TextEditingController();
    _confirmacionController = TextEditingController();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _confirmacionController.dispose();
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
          title: const Text('Reservas Tardos'),
          toolbarHeight: 68,
          leading: BackButton(onPressed: _volverAtras),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth < 560 ? constraints.maxWidth : 560,
              height: constraints.maxHeight,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
                children: [
                  const Icon(
                    Icons.meeting_room_outlined,
                    size: 38,
                    color: AppColors.verde,
                  ),
                  const SizedBox(height: 18),
                  const TextoApp(
                    texto: 'Empieza a planear.',
                    tipo: TipoTexto.titulo,
                  ),
                  const SizedBox(height: 6),
                  const TextoApp(
                    texto: 'Crea tu cuenta para guardar tus reservas y descubrir espacios únicos.',
                    tipo: TipoTexto.descripcion,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CampoTexto(
                              texto: 'Nombre de usuario',
                              controller: _nombreController,
                              tipoTeclado: TextInputType.name,
                              icono: Icons.person_outline,
                              validator: _viewModel.validarNombreDisponible,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            CampoTexto(
                              texto: 'Correo electrónico',
                              controller: _correoController,
                              tipoTeclado: TextInputType.emailAddress,
                              icono: Icons.mail_outline,
                              validator: _viewModel.validarCorreo,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            CampoTexto(
                              texto: 'Contraseña',
                              controller: _contrasenaController,
                              ocultarTexto: true,
                              icono: Icons.lock_outline,
                              validator: _viewModel.validarContrasena,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            CampoTexto(
                              texto: 'Confirmar contraseña',
                              controller: _confirmacionController,
                              ocultarTexto: true,
                              icono: Icons.lock_reset_outlined,
                              validator: (valor) =>
                                  _viewModel.validarConfirmacion(
                                    valor,
                                    _contrasenaController.text,
                                  ),
                              textInputAction: TextInputAction.done,
                            ),
                            const SizedBox(height: 12),
                            FormField<bool>(
                              initialValue: false,
                              validator: (aceptadas) => aceptadas == true
                                  ? null
                                  : 'Debes aceptar las condiciones.',
                              builder: (field) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    value: field.value ?? false,
                                    onChanged: (value) {
                                      setState(
                                        () => _condicionesAceptadas =
                                            value ?? false,
                                      );
                                      field.didChange(value);
                                    },
                                    title: const Text('Acepto las condiciones'),
                                  ),
                                  if (field.errorText != null)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 12),
                                      child: Text(
                                        field.errorText!,
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('¿Ya tienes una cuenta? '),
                        TextButton(
                          onPressed: _abrirAcceso,
                          child: const Text('Iniciar sesión'),
                        ),
                      ],
                    ),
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
              constraints: const BoxConstraints(maxWidth: 520),
              child: SizedBox(
                width: double.infinity,
                child: BotonGrande(
                  texto: 'REGISTRAR',
                  icono: CupertinoIcons.person_crop_circle_fill,
                  onPressed: _enviando ? null : _registrar,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool get _hayCambios =>
      _nombreController.text.isNotEmpty ||
      _correoController.text.isNotEmpty ||
      _contrasenaController.text.isNotEmpty ||
      _confirmacionController.text.isNotEmpty ||
      _condicionesAceptadas;

  Future<bool?> _confirmarAbandono() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Abandonar registro'),
        content: const Text(
          'Se perderán los datos introducidos si abandonas el formulario de registro.',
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
  }

  Future<void> _navegarAbandonando(VoidCallback navegar) async {
    if (!_hayCambios) {
      navegar();
      return;
    }
    final confirmar = await _confirmarAbandono();
    if (!mounted || confirmar != true) return;
    navegar();
  }

  Future<void> _abandonarFormulario() async {
    await _navegarAbandonando(() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/login');
      }
    });
  }

  Future<void> _volverAtras() async {
    await _navegarAbandonando(() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/login');
      }
    });
  }

  Future<void> _abrirAcceso() async {
    await _navegarAbandonando(() => context.push('/login?mostrarFlecha=true'));
  }

  void _registrar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _enviando = true);
    final usuario = _viewModel.registrar(
      nombre: _nombreController.text,
      correo: _correoController.text,
      contrasena: _contrasenaController.text,
    );
    if (usuario == null) {
      setState(() => _enviando = false);
      return;
    }

    final query = Uri(
      queryParameters: {
        'nombre': usuario.nombre,
        'correo': usuario.correo,
        'contrasena': usuario.contrasena,
        'registro': 'ok',
      },
    ).query;
    context.go('/login?$query');
  }
}
