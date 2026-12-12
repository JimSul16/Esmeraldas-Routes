import 'package:flutter/material.dart';

import 'estado_vacio.dart';

/// Error de BD, JSON o red con boton para reintentar.
class EstadoError extends StatelessWidget {
  const EstadoError({super.key, required this.mensaje, required this.onReintentar});
  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) => EstadoVacio(
        icono: Icons.cloud_off,
        titulo: 'Algo salió mal',
        mensaje: mensaje,
        textoAccion: 'Reintentar',
        onAccion: onReintentar,
      );
}
