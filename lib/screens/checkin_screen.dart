import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../logic/geo_utils.dart';
import '../logic/niveles.dart';
import '../logic/verificador_checkin.dart';
import '../models/lugar.dart';
import '../services/camara_service.dart';
import '../services/ubicacion_service.dart';
import '../state/lugares_provider.dart';
import '../state/navegacion_provider.dart';
import '../state/pasaporte_provider.dart';
import '../state/ubicacion_provider.dart';
import '../widgets/confeti.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/sello_widget.dart';
import '../widgets/tarjeta_permiso.dart';
import 'detalle_lugar_screen.dart' show comoLlegar;

enum _Paso { foto, verificando, sinUbicacion, aprobado, rechazado, guardado }

/// Check-in verificado: foto + GPS + regla de distancia (F4, seccion 6.1).
class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key, required this.lugarId});
  final String lugarId;

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  _Paso _paso = _Paso.foto;
  String? _fotoPath;
  LecturaUbicacion? _lectura;
  ResultadoCheckin? _resultado;
  bool _selloNuevo = false;
  bool _guardando = false;
  bool _tomandoFoto = false;
  final _nota = TextEditingController();
  late final CamaraService _camara;

  @override
  void initState() {
    super.initState();
    _camara = context.read<CamaraService>();
    _recuperarFotoPerdida();
  }

  @override
  void dispose() {
    _nota.dispose();
    // Si el usuario sale sin guardar, la foto no queda huerfana.
    if (_paso != _Paso.guardado && _fotoPath != null) {
      _camara.borrar(_fotoPath!);
    }
    super.dispose();
  }

  Future<void> _recuperarFotoPerdida() async {
    final recuperada = await _camara.recuperarPerdida();
    if (!mounted || recuperada?.ruta == null) return;
    setState(() => _fotoPath = recuperada!.ruta);
    _verificar();
  }

  Future<void> _tomarFoto() async {
    if (_tomandoFoto) return;
    setState(() => _tomandoFoto = true);
    final camara = _camara;
    final mensajero = ScaffoldMessenger.of(context);
    final resultado = await camara.tomarFoto();
    if (!mounted) return;
    setState(() => _tomandoFoto = false);

    switch (resultado.estado) {
      case EstadoFoto.cancelada:
        return; // Volver sin error.
      case EstadoFoto.permisoDenegado:
      case EstadoFoto.error:
        mensajero.showSnackBar(
          SnackBar(
            content: Text(resultado.mensaje ?? 'No se pudo usar la cámara.'),
            action: resultado.estado == EstadoFoto.permisoDenegado
                ? SnackBarAction(
                    label: 'Abrir ajustes',
                    onPressed: () =>
                        context.read<UbicacionProvider>().abrirAjustesApp(),
                  )
                : null,
          ),
        );
        return;
      case EstadoFoto.ok:
        if (_fotoPath != null) await camara.borrar(_fotoPath!);
        setState(() => _fotoPath = resultado.ruta);
        await _verificar();
    }
  }

  Future<void> _verificar() async {
    final lugar = context.read<LugaresProvider>().porId(widget.lugarId);
    if (lugar == null) return;
    setState(() => _paso = _Paso.verificando);
    final lectura = await context.read<UbicacionProvider>().actualizar(
      precisa: true,
    );
    if (!mounted) return;
    if (!lectura.disponible) {
      setState(() {
        _lectura = lectura;
        _paso = _Paso.sinUbicacion;
      });
      return;
    }
    final resultado = verificarCheckin(
      usuario: lectura.coordenada!,
      precisionM: lectura.precisionM!,
      lugar: Coordenada(lugar.lat, lugar.lng),
    );
    setState(() {
      _lectura = lectura;
      _resultado = resultado;
      _paso = resultado.aprobado ? _Paso.aprobado : _Paso.rechazado;
    });
    if (resultado.aprobado) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _guardar(Lugar lugar) async {
    if (_guardando) return;
    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final nuevo = await context.read<PasaporteProvider>().registrarVisita(
        lugar: lugar,
        fotoPath: _fotoPath!,
        posicion: _lectura!.coordenada!,
        precisionM: _lectura!.precisionM!,
        resultado: _resultado!,
        modoDemo: _lectura!.demo,
        nota: _nota.text,
      );
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _selloNuevo = nuevo;
        _paso = _Paso.guardado;
      });
    } catch (e) {
      mensajero.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la visita.')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    final lugar = lugares.porId(widget.lugarId);
    if (lugar == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EstadoVacio(
          icono: Icons.wrong_location,
          titulo: 'Lugar no encontrado',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Sellar: ${lugar.nombre}')),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _VistaFoto(
                  ruta: _fotoPath,
                  cargando: _tomandoFoto,
                  onTomar: _paso == _Paso.guardado ? null : _tomarFoto,
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: KeyedSubtree(
                    key: ValueKey(_paso),
                    child: _contenidoPaso(lugar),
                  ),
                ),
              ],
            ),
          ),
          // Confeti solo cuando la visita gano un sello nuevo.
          if (_paso == _Paso.guardado && _selloNuevo)
            const Positioned.fill(child: Confeti()),
        ],
      ),
    );
  }

  Widget _contenidoPaso(Lugar lugar) {
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    switch (_paso) {
      case _Paso.foto:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('1. Toma una foto en el lugar', style: texto.titleMedium),
            const SizedBox(height: 4),
            const Text(
              'Luego verificaremos con GPS que estés a menos de '
              '300 m. La foto y tu ubicación solo se guardan en este '
              'teléfono.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _tomandoFoto ? null : _tomarFoto,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Tomar foto'),
            ),
          ],
        );
      case _Paso.verificando:
        return Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text('Verificando ubicación...', style: texto.titleMedium),
          ],
        );
      case _Paso.sinUbicacion:
        return TarjetaPermiso(lectura: _lectura!, onReintentar: _verificar);
      case _Paso.rechazado:
        final r = _resultado!;
        final porPrecision = r.estado == EstadoCheckin.precisionInsuficiente;
        // Sobre errorContainer el color primario contrasta mal (tema oscuro).
        final estiloBorde = OutlinedButton.styleFrom(
          foregroundColor: esquema.onErrorContainer,
          side: BorderSide(color: esquema.onErrorContainer),
        );
        return Card(
          color: esquema.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      porPrecision ? Icons.gps_not_fixed : Icons.wrong_location,
                      color: esquema.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        porPrecision ? 'Señal insuficiente' : 'Aún no llegas',
                        style: texto.titleMedium?.copyWith(
                          color: esquema.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  r.mensaje,
                  style: texto.bodyLarge?.copyWith(
                    color: esquema.onErrorContainer,
                  ),
                ),
                if (porPrecision)
                  Text(
                    'Precisión actual: ${_lectura!.precisionM!.round()} m '
                    '(se necesita 100 m o menos).',
                    style: TextStyle(color: esquema.onErrorContainer),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _verificar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                    OutlinedButton.icon(
                      style: estiloBorde,
                      onPressed: () {
                        context.read<NavegacionProvider>().verEnMapa(lugar.id);
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      },
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Ver en mapa'),
                    ),
                    OutlinedButton.icon(
                      style: estiloBorde,
                      onPressed: () => comoLlegar(context, lugar),
                      icon: const Icon(Icons.directions),
                      label: const Text('Cómo llegar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      case _Paso.aprobado:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.verified, color: esquema.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_resultado!.mensaje, style: texto.titleMedium),
                ),
              ],
            ),
            if (_lectura!.demo)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Modo demo: esta visita quedará marcada como '
                  '"Demo".',
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _nota,
              maxLength: 200,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: '¿Qué te pareció?',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _guardando ? null : () => _guardar(lugar),
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.approval),
              label: const Text('Guardar en mi pasaporte'),
            ),
          ],
        );
      case _Paso.guardado:
        return _Celebracion(lugar: lugar, selloNuevo: _selloNuevo);
    }
  }
}

class _VistaFoto extends StatelessWidget {
  const _VistaFoto({required this.ruta, required this.cargando, this.onTomar});
  final String? ruta;
  final bool cargando;
  final VoidCallback? onTomar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: esquema.surfaceContainerHighest,
          child: InkWell(
            onTap: onTomar,
            child: ruta == null
                ? Center(
                    child: cargando
                        ? const CircularProgressIndicator()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                size: 56,
                                color: esquema.onSurfaceVariant,
                              ),
                              const SizedBox(height: 8),
                              const Text('Toca para tomar la foto'),
                            ],
                          ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(File(ruta!), fit: BoxFit.cover),
                      if (onTomar != null)
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: FilledButton.tonalIcon(
                            onPressed: onTomar,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Repetir'),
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

class _Celebracion extends StatelessWidget {
  const _Celebracion({required this.lugar, required this.selloNuevo});
  final Lugar lugar;
  final bool selloNuevo;

  @override
  Widget build(BuildContext context) {
    final pasaporte = context.watch<PasaporteProvider>();
    final categoria = context.read<LugaresProvider>().categoria(
      lugar.categoriaId,
    );
    final texto = Theme.of(context).textTheme;
    final nivel = pasaporte.nivel;
    final subioNivel =
        selloNuevo &&
        nivel != Nivel.visitante &&
        pasaporte.totalSellos == nivel.minimoSellos;

    return Column(
      children: [
        SelloWidget(
              nombre: lugar.nombre,
              obtenido: true,
              categoria: categoria,
              tamano: 120,
            )
            .animate()
            .moveY(
              begin: -220,
              end: 0,
              duration: 700.ms,
              curve: Curves.bounceOut,
            )
            .fadeIn(duration: 200.ms)
            .scaleXY(begin: 1.4, end: 1, duration: 700.ms),
        const SizedBox(height: 16),
        Text(
          selloNuevo ? '¡Nuevo sello!' : 'Visita guardada',
          style: texto.headlineSmall,
        ).animate().fadeIn(delay: 600.ms),
        const SizedBox(height: 4),
        Text(
          selloNuevo
              ? 'Ya tienes ${pasaporte.totalSellos} '
                    '${pasaporte.totalSellos == 1 ? 'sello' : 'sellos'}. '
                    'Nivel: ${nivel.nombre}.'
              : 'Este lugar ya estaba sellado; la foto se agregó a tu galería.',
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 700.ms),
        if (subioNivel)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Chip(
              avatar: const Icon(Icons.military_tech),
              label: Text('¡Subiste a ${nivel.nombre}!'),
            ),
          ).animate().fadeIn(delay: 900.ms).shake(delay: 900.ms),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            context.read<NavegacionProvider>().irA(
              NavegacionProvider.pasaporte,
            );
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
          icon: const Icon(Icons.menu_book),
          label: const Text('Ver mi pasaporte'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver al lugar'),
        ),
      ],
    );
  }
}
