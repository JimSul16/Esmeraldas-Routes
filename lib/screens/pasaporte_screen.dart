import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../logic/niveles.dart';
import '../models/visita.dart';
import '../services/camara_service.dart';
import '../state/ajustes_provider.dart';
import '../state/cuenta_provider.dart';
import '../state/estado_carga.dart';
import '../state/lugares_provider.dart';
import '../state/navegacion_provider.dart';
import '../state/pasaporte_provider.dart';
import '../theme.dart';
import '../widgets/barra_progreso_canton.dart';
import '../widgets/carne_pasaporte.dart';
import '../widgets/estado_cargando.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/sello_widget.dart';
import 'inicio_screen.dart' show abrirDetalle;

/// Pasaporte Esmeraldeno: nivel, progreso por canton, sellos y galeria.
class PasaporteScreen extends StatelessWidget {
  const PasaporteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pasaporte = context.watch<PasaporteProvider>();
    final lugares = context.watch<LugaresProvider>();

    final Widget cuerpo;
    if (pasaporte.estado == EstadoCarga.error) {
      cuerpo = EstadoError(
        mensaje: pasaporte.error ?? '',
        onReintentar: pasaporte.cargar,
      );
    } else if (pasaporte.estado != EstadoCarga.listo ||
        lugares.estado != EstadoCarga.listo) {
      cuerpo = const EstadoCargando(tarjetas: 2);
    } else if (pasaporte.visitas.isEmpty) {
      cuerpo = EstadoVacio(
        icono: Icons.menu_book,
        titulo: 'Aún no tienes sellos',
        mensaje:
            'Empieza por la playa más cercana: toma una foto en el '
            'lugar y sella tu primera visita.',
        textoAccion: 'Explorar lugares',
        onAccion: () =>
            context.read<NavegacionProvider>().irA(NavegacionProvider.inicio),
      );
    } else {
      cuerpo = const _Contenido();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pasaporte Esmeraldeño')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: cuerpo,
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final pasaporte = context.watch<PasaporteProvider>();
    final lugares = context.watch<LugaresProvider>();
    final texto = Theme.of(context).textTheme;
    final progreso = progresoPorCanton(lugares.lugares, pasaporte.sellos);

    final usuario = context.watch<CuentaProvider>().usuario;
    final numeroLocal = context.watch<AjustesProvider>().numeroPasaporteLocal;
    final numero = usuario?.numeroPasaporte ?? numeroLocal;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (numero != null) ...[
          CarnePasaporte(
                numero: numero,
                nombre: usuario?.nombre ?? 'Viajero',
                nivel: pasaporte.nivel,
                sellos: pasaporte.totalSellos,
                totalLugares: lugares.lugares.length,
                conCuenta: usuario?.numeroPasaporte != null,
              )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: 6),
          Text(
            'Toca el carné para ver tu código QR.',
            textAlign: TextAlign.center,
            style: texto.bodySmall,
          ),
          const SizedBox(height: 18),
        ],
        _TarjetaNivel(
          nivel: pasaporte.nivel,
          sellos: pasaporte.totalSellos,
          total: lugares.lugares.length,
          faltan: pasaporte.faltanParaSiguiente,
        ),
        const SizedBox(height: 24),
        Text('Progreso por cantón', style: texto.titleLarge),
        const SizedBox(height: 8),
        for (final p in progreso)
          BarraProgresoCanton(
            etiqueta: p.canton,
            sellos: p.sellos,
            total: p.total,
          ),
        const SizedBox(height: 24),
        Text('Sellos', style: texto.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 16,
          alignment: WrapAlignment.spaceAround,
          children: [
            for (final (i, l) in lugares.lugares.indexed)
              GestureDetector(
                onTap: () =>
                    abrirDetalle(context, l.id, heroTag: 'sello-${l.id}'),
                child: SelloWidget(
                  nombre: l.nombre,
                  obtenido: pasaporte.tieneSello(l.id),
                  categoria: lugares.categoria(l.categoriaId),
                ),
              ).animate().fadeIn(delay: (40 * i).ms, duration: 300.ms),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Mis fotos (${pasaporte.visitas.length})',
          style: texto.titleLarge,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pasaporte.visitas.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, i) =>
              _MiniaturaVisita(visita: pasaporte.visitas[i]),
        ),
        const SizedBox(height: 12),
        Text(
          'Tus fotos y ubicaciones se guardan solo en este teléfono.',
          style: texto.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _TarjetaNivel extends StatelessWidget {
  const _TarjetaNivel({
    required this.nivel,
    required this.sellos,
    required this.total,
    required this.faltan,
  });

  final Nivel nivel;
  final int sellos;
  final int total;
  final int? faltan;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final icono = switch (nivel) {
      Nivel.visitante => Icons.hiking,
      Nivel.explorador => Icons.explore,
      Nivel.embajador => Icons.military_tech,
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // Colores fijos de la marca: en tema oscuro el primario es claro y
        // el texto blanco perdia contraste.
        gradient: const LinearGradient(
          colors: [Color(0xFF0B7480), ColoresApp.manglar],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white24,
                child: Icon(icono, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nivel',
                      style: texto.labelLarge?.copyWith(color: Colors.white70),
                    ),
                    // El nombre del nivel cambia con un deslizamiento.
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (hijo, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.5),
                            end: Offset.zero,
                          ).animate(anim),
                          child: hijo,
                        ),
                      ),
                      child: Text(
                        nivel.nombre,
                        key: ValueKey(nivel),
                        style: texto.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Contador que sube desde 0 hasta los sellos actuales.
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: sellos),
                duration: Duration(milliseconds: 300 + 90 * sellos),
                curve: Curves.easeOutCubic,
                builder: (_, n, _) => Text(
                  '$n/$total',
                  style: texto.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total == 0 ? 0 : sellos / total),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 10,
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            faltan == null
                ? '¡Nivel máximo! Eres embajador de Esmeraldas.'
                : 'Te ${faltan == 1 ? 'falta 1 sello' : 'faltan $faltan sellos'} '
                      'para el siguiente nivel.',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _MiniaturaVisita extends StatelessWidget {
  const _MiniaturaVisita({required this.visita});
  final Visita visita;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        color: esquema.surfaceContainerHighest,
        child: InkWell(
          onTap: () => _abrir(context),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(visita.fotoPath),
                fit: BoxFit.cover,
                cacheWidth: 300,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_outlined),
              ),
              if (visita.modoDemo)
                const Positioned(top: 4, left: 4, child: _EtiquetaDemo()),
            ],
          ),
        ),
      ),
    );
  }

  void _abrir(BuildContext context) {
    final lugar = context.read<LugaresProvider>().porId(visita.lugarId);
    final fecha = DateFormat(
      'd MMM yyyy, HH:mm',
      'es',
    ).format(visita.fecha.toLocal());
    showDialog<void>(
      context: context,
      builder: (dialogo) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.file(
              File(visita.fotoPath),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 160,
                child: Center(child: Text('La foto ya no está disponible')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lugar?.nombre ?? 'Lugar',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (visita.modoDemo) const _EtiquetaDemo(),
                    ],
                  ),
                  Text(fecha),
                  Text(
                    'A ${visita.distanciaM.round()} m del lugar · '
                    'precisión ${visita.precisionM.round()} m',
                  ),
                  if (visita.nota != null) ...[
                    const SizedBox(height: 8),
                    Text('"${visita.nota}"'),
                  ],
                ],
              ),
            ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _confirmarEliminar(context, dialogo),
                  child: const Text('Eliminar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogo),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarEliminar(
    BuildContext context,
    BuildContext dialogo,
  ) async {
    final pasaporte = context.read<PasaporteProvider>();
    final camara = context.read<CamaraService>();
    final ok = await showDialog<bool>(
      context: dialogo,
      builder: (c) => AlertDialog(
        title: const Text('¿Eliminar esta visita?'),
        content: const Text(
          'Se borrará la foto del teléfono. Si es la única '
          'visita de este lugar, perderás el sello.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await pasaporte.eliminarVisita(visita);
    await camara.borrar(visita.fotoPath);
    if (dialogo.mounted) Navigator.pop(dialogo);
  }
}

class _EtiquetaDemo extends StatelessWidget {
  const _EtiquetaDemo();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: esquema.tertiary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Demo',
        style: TextStyle(
          color: esquema.onTertiary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
