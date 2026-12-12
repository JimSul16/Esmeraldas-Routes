import 'package:flutter/material.dart';

import '../models/categoria.dart';

/// Imagen del lugar desde assets. Si el archivo aun no existe (imagenes
/// pendientes) muestra un degradado con el icono de la categoria.
class ImagenLugar extends StatelessWidget {
  const ImagenLugar({
    super.key,
    required this.asset,
    this.categoria,
    this.iconoGrande = false,
  });

  final String asset;
  final Categoria? categoria;
  final bool iconoGrande;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => _Respaldo(
        categoria: categoria,
        iconoGrande: iconoGrande,
      ),
    );
  }
}

class _Respaldo extends StatelessWidget {
  const _Respaldo({this.categoria, required this.iconoGrande});
  final Categoria? categoria;
  final bool iconoGrande;

  @override
  Widget build(BuildContext context) {
    final base = categoria?.colorUi ?? Theme.of(context).colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, Color.lerp(base, Colors.black, 0.35)!],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        categoria?.iconoUi ?? Icons.landscape,
        size: iconoGrande ? 96 : 48,
        color: Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}
