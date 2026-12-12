import 'package:flutter/material.dart';

import '../models/categoria.dart';

/// Chip con icono + color (nunca solo color) para una categoria.
class ChipCategoria extends StatelessWidget {
  const ChipCategoria({
    super.key,
    required this.categoria,
    this.onTap,
    this.seleccionado = false,
    this.compacto = false,
  });

  final Categoria categoria;
  final VoidCallback? onTap;
  final bool seleccionado;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final color = categoria.colorUi;
    if (compacto) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(categoria.iconoUi, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              categoria.nombre,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }
    return ActionChip(
      avatar: Icon(categoria.iconoUi,
          size: 18, color: seleccionado ? Colors.white : color),
      label: Text(categoria.nombre),
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : null,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor:
          seleccionado ? color : color.withValues(alpha: 0.12),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      onPressed: onTap,
    );
  }
}
