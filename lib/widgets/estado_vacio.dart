import 'package:flutter/material.dart';

/// Estado vacio: icono grande + texto + accion opcional.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    this.mensaje,
    this.textoAccion,
    this.onAccion,
  });

  final IconData icono;
  final String titulo;
  final String? mensaje;
  final String? textoAccion;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: esquema.primaryContainer,
              child: Icon(icono, size: 44, color: esquema.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(titulo,
                style: texto.titleLarge, textAlign: TextAlign.center),
            if (mensaje != null) ...[
              const SizedBox(height: 8),
              Text(mensaje!,
                  style: texto.bodyMedium
                      ?.copyWith(color: esquema.onSurfaceVariant),
                  textAlign: TextAlign.center),
            ],
            if (textoAccion != null && onAccion != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonal(onPressed: onAccion, child: Text(textoAccion!)),
            ],
          ],
        ),
      ),
    );
  }
}
