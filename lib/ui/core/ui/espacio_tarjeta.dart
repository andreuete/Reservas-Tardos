import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/ui/components/generic/texto_app.dart';

class EspacioTarjeta extends StatelessWidget {
  final Espacio espacio;

  const EspacioTarjeta({super.key, required this.espacio});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push('/espacios/${espacio.id}');
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF5D9178),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Image.asset(espacio.imagen, width: 250, height: 150),
            //Placeholder(
            //  color: Colors.black54,
            //  fallbackHeight: 200,
            //  fallbackWidth: 200,
            //),
            Align(
              alignment: Alignment.centerLeft,
              child: TextoApp(
                texto: espacio.nombre,
                tipo: TipoTexto.subtitulo,
                claro: true,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextoApp(
                texto:
                    "${espacio.zona} · ${espacio.capacidad} personas - ${espacio.tipo}",
                tipo: TipoTexto.cuerpo,
                claro: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
