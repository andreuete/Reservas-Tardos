import 'package:flutter/material.dart';

class CampoTexto extends StatelessWidget {
  final String texto;
  final bool ocultarTexto;
  final double ancho;
  final double alto;
  final TextEditingController? controller;
  final TextInputType tipoTeclado;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final IconData? icono;

  const CampoTexto({
    super.key,
    required this.texto,
    this.ocultarTexto = false,
    this.ancho = double.infinity,
    this.alto = 60,
    this.controller,
    this.tipoTeclado = TextInputType.text,
    this.validator,
    this.onChanged,
    this.textInputAction,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ancho,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: alto),
        child: TextFormField(
          controller: controller,
          obscureText: ocultarTexto,
          keyboardType: tipoTeclado,
          validator: validator,
          onChanged: onChanged,
          textInputAction: textInputAction,
          cursorWidth: 2,
          decoration: InputDecoration(
            labelText: texto,
            prefixIcon: icono == null ? null : Icon(icono),
          ),
        ),
      ),
    );
  }
}
