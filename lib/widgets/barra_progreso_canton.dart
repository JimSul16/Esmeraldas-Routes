import 'package:flutter/material.dart';

/// Barra que se llena animada con el progreso de un canton.
class BarraProgresoCanton extends StatelessWidget {
  const BarraProgresoCanton({
    super.key,
    required this.etiqueta,
    required this.sellos,
    required this.total,
  });

  final String etiqueta;
  final int sellos;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraccion = total == 0 ? 0.0 : sellos / total;
    final esquema = Theme.of(context).colorScheme;
    return Semantics(
      label: '$etiqueta: $sellos de $total lugares',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(etiqueta,
                        style: Theme.of(context).textTheme.bodyMedium)),
                Text('$sellos/$total',
                    style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraccion),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, valor, _) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: valor,
                  minHeight: 10,
                  backgroundColor: esquema.surfaceContainerHighest,
                  color: fraccion >= 1 ? esquema.secondary : esquema.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
