import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/data/repositories/usuarios_repository.dart';
import 'package:reservas_tardo/ui/acceso/ui/campo_texto.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/boton_grande.dart';
import 'package:flutter/cupertino.dart';
import 'package:reservas_tardo/ui/acceso/view_models/registro_view_model.dart';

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
        backgroundColor: const Color(0xFFF2E8C7),
        appBar: AppBar(
          title: const Text("Reservas Tardos · Registrar"),
          titleTextStyle: TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontFamily: "PlayfairDisplay",
            fontStyle: FontStyle.italic,
          ),
          backgroundColor: Color.fromARGB(255, 18, 11, 11),
          leading: BackButton(color: Colors.white, onPressed: _volverAtras),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const TextoApp(texto: "Crea tu cuenta", tipo: TipoTexto.titulo),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CampoTexto(
                    texto: 'Nombre de usuario',
                    controller: _nombreController,
                    tipoTeclado: TextInputType.name,
                    validator: _viewModel.validarNombreDisponible,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CampoTexto(
                    texto: 'Correo electrónico',
                    controller: _correoController,
                    tipoTeclado: TextInputType.emailAddress,
                    validator: _viewModel.validarCorreo,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CampoTexto(
                    texto: 'Contraseña',
                    controller: _contrasenaController,
                    ocultarTexto: true,
                    validator: _viewModel.validarContrasena,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CampoTexto(
                    texto: 'Confirmar contraseña',
                    controller: _confirmacionController,
                    ocultarTexto: true,
                    validator: (valor) => _viewModel.validarConfirmacion(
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
                          controlAffinity: ListTileControlAffinity.leading,
                          value: field.value ?? false,
                          onChanged: (value) {
                            setState(
                              () => _condicionesAceptadas = value ?? false,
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
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BotonGrande(
                  texto: "REGISTRAR",
                  icono: CupertinoIcons.person_crop_circle_fill,
                  onPressed: _enviando ? null : _registrar,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "¿Ya tienes una cuenta?",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 170.0,
                height: 33.0,
                child: OutlinedButton(
                  onPressed: _abrirAcceso,
                  child: const Text('Iniciar sesión'),
                ),
              ),
            ),
          ],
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
