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
      TipoTexto.titulo => Theme.of(context).textTheme.headlineLarge?.copyWith(
        color: claro ? Colors.white : AppColors.texto,
      ),
      TipoTexto.subtitulo =>
        Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: claro ? Colors.white : AppColors.texto),
      TipoTexto.cuerpo => TextStyle(
        fontSize: 16,
        height: 1.5,
        color: claro ? Colors.white : AppColors.texto,
      ),
      TipoTexto.descripcion => const TextStyle(fontSize: 13).copyWith(
        height: 1.5,
        color: claro ? const Color(0xFFE2E9E2) : AppColors.textoSecundario,
      ),
    };

    return Text(texto, style: estilo);
  }
}
