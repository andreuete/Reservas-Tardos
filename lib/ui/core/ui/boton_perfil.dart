import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:reservas_tardo/ui/core/ui/app_colors.dart';

class ButtonProfile extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback? onPressed;
  final Color? color;
  final double tamanoIcono;

  const ButtonProfile({
    super.key,
    required this.texto,
    required this.icono,
    this.onPressed,
    this.color,
    this.tamanoIcono = 24,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: color ?? AppColors.superficie,
        foregroundColor: AppColors.texto,
        side: const BorderSide(color: AppColors.borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Row(
        children: [
          Icon(icono, size: tamanoIcono, color: AppColors.verdeOscuro),
          const SizedBox(width: 12),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.texto,
            ),
          ),
          const Spacer(),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 24,
            color: AppColors.textoSecundario,
          ),
        ],
      ),
    );
  }
}
