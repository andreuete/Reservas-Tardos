import 'package:flutter/material.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

enum TipoTexto { titulo, subtitulo, cuerpo, descripcion }

class TextoApp extends StatelessWidget {
  final String texto;
  final TipoTexto tipo;
  final bool claro;

  const TextoApp({
    super.key,
    required this.texto,
    this.tipo = TipoTexto.cuerpo,
    this.claro = false,
  });

  @override
  Widget build(BuildContext context) {
    final estilo = switch (tipo) {
      TipoTexto.titulo => const TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.bold,
      ).copyWith(color: claro ? Colors.white : AppColors.texto),
      TipoTexto.subtitulo => const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ).copyWith(color: claro ? Colors.white : null),
      TipoTexto.cuerpo => TextStyle(
        fontSize: 16,
        color: claro ? Colors.white : null,
      ),
      TipoTexto.descripcion => const TextStyle(fontSize: 13).copyWith(
        color: claro ? const Color(0xFFD3D1D1) : const Color(0xFF221E1E),
      ),
    };

    return Text(texto, style: estilo);
  }
}
