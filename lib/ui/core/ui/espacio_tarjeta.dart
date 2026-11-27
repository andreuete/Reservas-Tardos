import 'package:flutter/material.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';
import 'package:reservas_tardo/ui/core/ui/texto_app.dart';

class EspacioTarjeta extends StatelessWidget {
  final Espacio espacio;
  final VoidCallback onTap;

  const EspacioTarjeta({
    super.key,
    required this.espacio,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.verde,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset(
              espacio.imagenAsset,
              height: 180,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextoApp(
                    texto: espacio.nombre,
                    tipo: TipoTexto.subtitulo,
                    claro: true,
                  ),
                  const SizedBox(height: 4),
                  TextoApp(
                    texto:
                        '${espacio.ubicacion} · ${espacio.aforo} personas · ${espacio.actividades.join(', ')}',
                    tipo: TipoTexto.cuerpo,
                    claro: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
