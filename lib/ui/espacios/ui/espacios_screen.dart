import 'package:flutter/material.dart';
import 'package:reservas_tardo/data/services/datos_demo.dart';
import 'package:reservas_tardo/ui/components/generic/appbar_icono.dart';
import 'package:reservas_tardo/ui/components/generic/texto_app.dart';
import 'package:reservas_tardo/ui/core/ui/espacio_tarjeta.dart';

class EspaciosScreen extends StatelessWidget {
  const EspaciosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppbarIcono(
        nombrePagina: "Reservas Tardo",
        fallbackRoute: '/login',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextoApp(
            texto: "Tu próximo espacio, más cerca",
            tipo: TipoTexto.titulo,
          ),
          TextoApp(
            texto: "Escoge entre todas nuestras salas disponibles",
            tipo: TipoTexto.descripcion,
          ),
          ...DatosDemo.espacios.map(
            (espacio) => EspacioTarjeta(espacio: espacio),
          ),
        ],
      ),
    );
  }
}
