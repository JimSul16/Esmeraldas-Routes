import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/categoria.dart';

/// Sello circular del pasaporte. Bloqueado = gris con candado.
class SelloWidget extends StatelessWidget {
  const SelloWidget({
    super.key,
    required this.nombre,
    required this.obtenido,
    this.categoria,
    this.tamano = 76,
  });

  final String nombre;
  final bool obtenido;
  final Categoria? categoria;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final color = obtenido
        ? (categoria?.colorUi ?? esquema.primary)
        : esquema.outlineVariant;
    // Inclinacion pseudoaleatoria estable para que parezca sellado a mano.
    final angulo = obtenido ? ((nombre.hashCode % 15) - 7) * math.pi / 180 : 0.0;

    return Semantics(
      label: '$nombre, ${obtenido ? 'sello obtenido' : 'sello bloqueado'}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: angulo,
            child: Container(
              width: tamano,
              height: tamano,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: obtenido ? 0.12 : 0.08),
                border: Border.all(color: color, width: 3),
              ),
              child: Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: color.withValues(alpha: 0.6), width: 1.5),
                ),
                child: Icon(
                  obtenido ? (categoria?.iconoUi ?? Icons.verified) : Icons.lock,
                  color: color,
                  size: tamano * 0.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: tamano + 16,
            child: Text(
              nombre,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: obtenido ? null : esquema.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
