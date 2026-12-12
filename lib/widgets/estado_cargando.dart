import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Esqueletos de tarjetas mientras se cargan los datos.
class EstadoCargando extends StatelessWidget {
  const EstadoCargando({super.key, this.tarjetas = 3, this.alto = 180});
  final int tarjetas;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: tarjetas,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, i) => Semantics(
        label: 'Cargando',
        child: Container(
          height: alto,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1200.ms, delay: (i * 120).ms),
      ),
    );
  }
}
