import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/geo_utils.dart';
import '../models/categoria.dart';
import '../models/lugar.dart';
import '../state/lugares_provider.dart';
import '../state/pasaporte_provider.dart';
import 'chip_categoria.dart';
import 'imagen_lugar.dart';

/// Tarjeta con imagen a sangre, nombre, canton, distancia y estado de sello.
class TarjetaLugar extends StatelessWidget {
  const TarjetaLugar({
    super.key,
    required this.lugar,
    required this.onTap,
    this.distanciaM,
    this.subtitulo,
    this.alto = 200,
    this.heroTag,
  });

  final Lugar lugar;
  final VoidCallback onTap;
  final double? distanciaM;
  final String? subtitulo;
  final double alto;

  /// Etiqueta Hero; por defecto `lugar-<id>`.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final categoria = context.select<LugaresProvider, Categoria?>(
        (p) => p.categoria(lugar.categoriaId));
    final sellado =
        context.select<PasaporteProvider, bool>((p) => p.tieneSello(lugar.id));
    final texto = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: '${lugar.nombre}, ${lugar.canton}'
          '${sellado ? ', visitado' : ''}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: alto,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag ?? 'lugar-${lugar.id}',
                  child: ImagenLugar(
                      asset: lugar.imagenAsset, categoria: categoria),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.35, 1],
                      colors: [Colors.transparent, Color(0xCC000000)],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: categoria == null
                      ? const SizedBox()
                      : ChipCategoria(categoria: categoria, compacto: true),
                ),
                if (sellado)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Tooltip(
                      message: 'Sello obtenido',
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.verified,
                            color: Theme.of(context).colorScheme.secondary,
                            size: 22),
                      ),
                    ),
                  ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lugar.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: texto.titleLarge?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place,
                              size: 14, color: Colors.white70),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              [
                                lugar.canton,
                                if (distanciaM != null)
                                  formatearDistancia(distanciaM!),
                              ].join(' · '),
                              style: texto.bodySmall
                                  ?.copyWith(color: Colors.white70),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitulo!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: texto.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
