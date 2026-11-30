import 'package:flutter/material.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ancho,
      child: Container(
        height: alto,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.azul,
        ),
        child: Center(
          child: TextFormField(
            controller: controller,
            obscureText: ocultarTexto,
            keyboardType: tipoTeclado,
            validator: validator,
            onChanged: onChanged,
            textInputAction: textInputAction,
            style: const TextStyle(color: Colors.white),
            cursorWidth: 2,
            cursorColor: Colors.white,
            decoration: InputDecoration(
              labelText: texto,
              labelStyle: const TextStyle(color: Colors.white),
              floatingLabelStyle: const TextStyle(color: Colors.white),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }
}
