import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../logic/geo_utils.dart';
import '../models/lugar.dart';
import '../services/rutas_externas_service.dart';
import '../state/lugares_provider.dart';
import '../state/navegacion_provider.dart';
import '../state/pasaporte_provider.dart';
import '../state/ubicacion_provider.dart';
import '../widgets/chip_categoria.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/imagen_lugar.dart';

class DetalleLugarScreen extends StatelessWidget {
  const DetalleLugarScreen({super.key, required this.args});
  final ArgsDetalle args;

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    final lugar = lugares.porId(args.lugarId);
    if (lugar == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EstadoVacio(
          icono: Icons.wrong_location,
          titulo: 'Lugar no encontrado',
        ),
      );
    }
    final categoria = lugares.categoria(lugar.categoriaId);
    final distancia = context.watch<UbicacionProvider>().distanciaA(lugar);
    final pasaporte = context.watch<PasaporteProvider>();
    final sellado = pasaporte.tieneSello(lugar.id);
    final visitas = pasaporte.visitasDe(lugar.id);
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            foregroundColor: Colors.white,
            backgroundColor: categoria?.colorUi ?? esquema.primary,
            actions: [_BotonFavorito(lugarId: lugar.id)],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: args.heroTag ?? 'lugar-${lugar.id}',
                    child: ImagenLugar(
                      asset: lugar.imagenAsset,
                      categoria: categoria,
                      iconoGrande: true,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x88000000),
                          Colors.transparent,
                          Colors.transparent,
                          Color(0x66000000),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverList.list(
              children: [
                Text(lugar.nombre, style: texto.headlineMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (categoria != null)
                      ChipCategoria(categoria: categoria, compacto: true),
                    _Dato(Icons.place, lugar.canton),
                    _Dato(
                      Icons.near_me,
                      distancia == null
                          ? 'Distancia no disponible'
                          : 'A ${formatearDistancia(distancia)}',
                    ),
                    if (sellado) _Dato(Icons.verified, 'Sello obtenido'),
                  ],
                ),
                const SizedBox(height: 20),
                Text(lugar.descripcion, style: texto.bodyLarge),
                if (lugar.historia != null) ...[
                  const SizedBox(height: 24),
                  Text('Historia', style: texto.titleLarge),
                  const SizedBox(height: 8),
                  Text(lugar.historia!, style: texto.bodyLarge),
                ],
                if (lugar.horario != null || lugar.precioRef != null) ...[
                  const SizedBox(height: 24),
                  Text('Información práctica', style: texto.titleLarge),
                  if (lugar.horario != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: const Text('Horario'),
                      subtitle: Text(lugar.horario!),
                    ),
                  if (lugar.precioRef != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.payments_outlined),
                      title: const Text('Precio referencial'),
                      subtitle: Text(lugar.precioRef!),
                    ),
                ],
                if (visitas.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('Tus visitas (${visitas.length})',
                      style: texto.titleLarge),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: visitas.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(visitas[i].fotoPath),
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 90,
                            color: esquema.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _verEnMapa(context, lugar),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Ver en mapa'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => comoLlegar(context, lugar),
                        icon: const Icon(Icons.directions),
                        label: const Text('Cómo llegar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Imagen: ${lugar.creditoImagen}',
                  style: texto.bodySmall
                      ?.copyWith(color: esquema.onSurfaceVariant),
                ),
              ]
                  .animate(interval: 40.ms)
                  .fadeIn(duration: 280.ms)
                  .slideY(begin: 0.05),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: esquema.tertiary,
              foregroundColor: esquema.onTertiary,
            ),
            onPressed: () => Navigator.pushNamed(context, Rutas.checkin,
                arguments: lugar.id),
            icon: Icon(sellado ? Icons.add_a_photo : Icons.approval),
            label: Text(sellado ? 'Registrar otra visita' : 'Sellar visita'),
          ),
        ),
      ),
    );
  }

  void _verEnMapa(BuildContext context, Lugar lugar) {
    context.read<NavegacionProvider>().verEnMapa(lugar.id);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }
}

/// Abre indicaciones externas; avisa si no hay app de mapas.
Future<void> comoLlegar(BuildContext context, Lugar lugar) async {
  final mensajero = ScaffoldMessenger.of(context);
  final ok = await context
      .read<RutasExternasService>()
      .comoLlegar(lugar.lat, lugar.lng);
  if (!ok) {
    mensajero.showSnackBar(const SnackBar(
        content: Text('No se encontró una app de mapas o navegador.')));
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.icono, this.texto);
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: esquema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: esquema.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(texto, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _BotonFavorito extends StatelessWidget {
  const _BotonFavorito({required this.lugarId});
  final String lugarId;

  @override
  Widget build(BuildContext context) {
    final esFavorito =
        context.select<LugaresProvider, bool>((p) => p.esFavorito(lugarId));
    return IconButton(
      tooltip: esFavorito ? 'Quitar de favoritos' : 'Agregar a favoritos',
      onPressed: () async {
        final mensajero = ScaffoldMessenger.of(context);
        try {
          await context.read<LugaresProvider>().alternarFavorito(lugarId);
        } catch (_) {
          mensajero.showSnackBar(const SnackBar(
              content: Text('No se pudo guardar el favorito.')));
        }
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
          child: child,
        ),
        child: Icon(
          esFavorito ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(esFavorito),
          color: esFavorito ? const Color(0xFFFF5A6E) : Colors.white,
        ),
      ),
    );
  }
}
