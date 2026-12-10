import 'package:flutter/material.dart';
import 'package:reservas_tardo/domain/models/espacio.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

class EspacioTarjeta extends StatelessWidget {
  final Espacio espacio;
  final VoidCallback onTap;

  const EspacioTarjeta({super.key, required this.espacio, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 9),
      child: Semantics(
        button: true,
        label:
            '${espacio.nombre}, ${espacio.ubicacion}, aforo ${espacio.aforo}. Ver detalles.',
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: 'espacio-${espacio.id}',
                    child: Image.asset(
                      espacio.imagenAsset,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.superficie.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.people_alt_outlined,
                            size: 16,
                            color: AppColors.verdeOscuro,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Hasta ${espacio.aforo}',
                            style: const TextStyle(
                              color: AppColors.verdeOscuro,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 17),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            espacio.nombre,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontFamily: 'PlayfairDisplay',
                                  fontSize: 23,
                                ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.textoSecundario,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  espacio.ubicacion,
                                  style: const TextStyle(
                                    color: AppColors.textoSecundario,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: espacio.actividades
                                .take(3)
                                .map(
                                  (actividad) => Chip(
                                    label: Text(actividad),
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.verde,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
