import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ubicacion_service.dart';
import '../state/ubicacion_provider.dart';

/// Explica por que no hay ubicacion y ofrece la accion para resolverlo.
class TarjetaPermiso extends StatelessWidget {
  const TarjetaPermiso({super.key, required this.lectura, this.onReintentar});

  final LecturaUbicacion lectura;
  final VoidCallback? onReintentar;

  @override
  Widget build(BuildContext context) {
    final ubicacion = context.read<UbicacionProvider>();
    final esquema = Theme.of(context).colorScheme;

    late final IconData icono;
    late final String titulo;
    late final String mensaje;
    late final String accion;
    late final Future<void> Function() alPulsar;

    switch (lectura.estado) {
      case EstadoUbicacion.servicioApagado:
        icono = Icons.location_disabled;
        titulo = 'Ubicación apagada';
        mensaje =
            'Activa el GPS para ver qué tienes cerca y sellar tus visitas.';
        accion = 'Activar ubicación';
        alPulsar = () async {
          await ubicacion.abrirAjustesUbicacion();
        };
      case EstadoUbicacion.permisoDenegadoSiempre:
        icono = Icons.location_off;
        titulo = 'Permiso de ubicación denegado';
        mensaje = 'Lo usamos solo para medir distancias y verificar tus '
            'sellos. Tu ubicación no sale del teléfono.';
        accion = 'Abrir ajustes';
        alPulsar = () async {
          await ubicacion.abrirAjustesApp();
        };
      case EstadoUbicacion.permisoDenegado:
        icono = Icons.location_off;
        titulo = 'Necesitamos tu ubicación';
        mensaje = 'Lo usamos solo para medir distancias y verificar tus '
            'sellos. Tu ubicación no sale del teléfono.';
        accion = 'Permitir ubicación';
        alPulsar = () async {
          await ubicacion.solicitarPermiso();
          onReintentar?.call();
        };
      case EstadoUbicacion.error:
      case EstadoUbicacion.ok:
        icono = Icons.gps_not_fixed;
        titulo = 'Sin señal GPS';
        mensaje = lectura.mensaje ?? 'No pudimos obtener tu ubicación.';
        accion = 'Reintentar';
        alPulsar = () async {
          onReintentar?.call();
        };
    }

    return Card(
      color: esquema.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: esquema.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(titulo,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: esquema.onSecondaryContainer)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(mensaje,
                style: TextStyle(color: esquema.onSecondaryContainer)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: alPulsar, child: Text(accion)),
            ),
          ],
        ),
      ),
    );
  }
}
