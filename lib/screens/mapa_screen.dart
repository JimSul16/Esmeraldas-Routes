import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/geo_utils.dart';
import '../models/categoria.dart';
import '../models/lugar.dart';
import '../state/estado_carga.dart';
import '../state/lugares_provider.dart';
import '../state/navegacion_provider.dart';
import '../state/pasaporte_provider.dart';
import '../state/ubicacion_provider.dart';
import '../widgets/chip_categoria.dart';
import '../widgets/estado_cargando.dart';
import '../widgets/imagen_lugar.dart';
import 'detalle_lugar_screen.dart' show comoLlegar;
import 'inicio_screen.dart' show abrirDetalle;

/// Mapa OpenStreetMap con lugares por categoria y estado de visita (F8).
class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  static const _centroProvincia = LatLng(0.85, -79.55);
  static const _agenteUsuario = 'ec.edu.epn.esfot.esmeraldas_explorer';

  static const _zoomLugar = 14.0;

  final _mapa = MapController();
  bool _listo = false;
  String? _filtro;

  /// Camara inicial. Si se llega desde "Ver en mapa", el mapa nace ya
  /// centrado en el lugar: mover la camara justo al crearse el mapa dejaba
  /// la capa de mosaicos sin cargar.
  late LatLng _centroInicial = _centroProvincia;
  late double _zoomInicial = 8.5;
  String? _lugarInicial;

  @override
  void initState() {
    super.initState();
    final id = context.read<NavegacionProvider>().lugarEnfocado;
    final lugar = context.read<LugaresProvider>().porId(id);
    if (lugar != null) {
      _lugarInicial = lugar.id;
      _centroInicial = LatLng(lugar.lat, lugar.lng);
      _zoomInicial = _zoomLugar;
    }
  }

  void _alEstarListo() {
    _listo = true;
    _enfocarPendiente();
  }

  void _enfocarPendiente() {
    if (!_listo) return;
    final nav = context.read<NavegacionProvider>();
    final id = nav.tomarLugarEnfocado();
    final lugar = context.read<LugaresProvider>().porId(id);
    if (lugar == null) return;
    // El lugar inicial ya esta centrado; solo se mueve si el mapa ya
    // estaba abierto.
    if (lugar.id != _lugarInicial) {
      _mapa.move(LatLng(lugar.lat, lugar.lng), _zoomLugar);
    }
    _lugarInicial = null;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _mostrarLugar(lugar));
  }

  Future<void> _irAMiUbicacion() async {
    final ubicacion = context.read<UbicacionProvider>();
    final mensajero = ScaffoldMessenger.of(context);
    final lectura = await ubicacion.actualizar();
    if (!mounted) return;
    if (lectura.disponible) {
      final c = lectura.coordenada!;
      _mapa.move(LatLng(c.lat, c.lng), 13);
    } else {
      mensajero.showSnackBar(SnackBar(
        content: const Text('No pudimos obtener tu ubicación.'),
        action: SnackBarAction(
          label: 'Ajustes',
          onPressed: ubicacion.abrirAjustesApp,
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    final pasaporte = context.watch<PasaporteProvider>();
    final ubicacion = context.watch<UbicacionProvider>();
    final nav = context.watch<NavegacionProvider>();
    if (nav.lugarEnfocado != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enfocarPendiente());
    }

    if (lugares.estado != EstadoCarga.listo) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mapa')),
        body: const EstadoCargando(tarjetas: 1, alto: 400),
      );
    }

    final visibles = lugares.lugares
        .where((l) => _filtro == null || l.categoriaId == _filtro)
        .toList();
    final posicion = ubicacion.posicion;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapa,
            options: MapOptions(
              initialCenter: _centroInicial,
              initialZoom: _zoomInicial,
              minZoom: 6,
              maxZoom: 18,
              onMapReady: _alEstarListo,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: _agenteUsuario,
              ),
              MarkerLayer(
                markers: [
                  for (final l in visibles)
                    Marker(
                      point: LatLng(l.lat, l.lng),
                      width: 44,
                      height: 44,
                      child: _Marcador(
                        lugar: l,
                        categoria: lugares.categoria(l.categoriaId),
                        visitado: pasaporte.tieneSello(l.id),
                        onTap: () => _mostrarLugar(l),
                      ),
                    ),
                  if (posicion != null)
                    Marker(
                      point: LatLng(posicion.lat, posicion.lng),
                      width: 24,
                      height: 24,
                      child: const _MarcadorUsuario(),
                    ),
                ],
              ),
              ExpandableAttributionLayer(
                alignment: Alignment.bottomLeft,
                expandedBuilder: (ctx) => GestureDetector(
                  onTap: () => launchUrl(
                    Uri.parse('https://www.openstreetmap.org/copyright'),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    '© Colaboradores de OpenStreetMap',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      decorationColor: DefaultTextStyle.of(ctx).style.color,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Todos'),
                      selected: _filtro == null,
                      onSelected: (_) => setState(() => _filtro = null),
                    ),
                  ),
                  for (final c in lugares.categorias)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChipCategoria(
                        categoria: c,
                        seleccionado: _filtro == c.id,
                        onTap: () => setState(
                            () => _filtro = _filtro == c.id ? null : c.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Positioned(
            right: 12,
            bottom: 96,
            child: _Leyenda(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Mi ubicación',
        onPressed: _irAMiUbicacion,
        child: ubicacion.cargando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5))
            : const Icon(Icons.my_location),
      ),
    );
  }

  void _mostrarLugar(Lugar lugar) {
    if (!mounted) return;
    final lugares = context.read<LugaresProvider>();
    final ubicacion = context.read<UbicacionProvider>();
    final sellado = context.read<PasaporteProvider>().tieneSello(lugar.id);
    final categoria = lugares.categoria(lugar.categoriaId);
    final distancia = ubicacion.distanciaA(lugar);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 84,
                      height: 84,
                      child: ImagenLugar(
                          asset: lugar.imagenAsset, categoria: categoria),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lugar.nombre,
                            style: Theme.of(hoja).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text([
                          lugar.canton,
                          if (distancia != null) formatearDistancia(distancia),
                        ].join(' · ')),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (categoria != null)
                              ChipCategoria(
                                  categoria: categoria, compacto: true),
                            const SizedBox(width: 6),
                            if (sellado)
                              const Icon(Icons.verified,
                                  size: 18, semanticLabel: 'Visitado'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => comoLlegar(context, lugar),
                      icon: const Icon(Icons.directions),
                      label: const Text('Cómo llegar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(hoja);
                        abrirDetalle(context, lugar.id,
                            heroTag: 'mapa-${lugar.id}');
                      },
                      child: const Text('Ver detalle'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Marcador extends StatelessWidget {
  const _Marcador({
    required this.lugar,
    required this.categoria,
    required this.visitado,
    required this.onTap,
  });

  final Lugar lugar;
  final Categoria? categoria;
  final bool visitado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = categoria?.colorUi ?? Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: '${lugar.nombre}${visitado ? ', visitado' : ', sin visitar'}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: visitado ? color : Colors.grey.shade500,
            border: Border.all(color: visitado ? Colors.white : color, width: 3),
            boxShadow: const [
              BoxShadow(blurRadius: 4, color: Colors.black26, offset: Offset(0, 2)),
            ],
          ),
          child: Icon(
            visitado ? Icons.verified : (categoria?.iconoUi ?? Icons.place),
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _MarcadorUsuario extends StatelessWidget {
  const _MarcadorUsuario();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Tu ubicación',
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF1E88E5),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
          ),
        ),
      );
}

class _Leyenda extends StatelessWidget {
  const _Leyenda();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    Widget fila(Color color, IconData icono, String texto) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 9,
              backgroundColor: color,
              child: Icon(icono, size: 11, color: Colors.white),
            ),
            const SizedBox(width: 6),
            Text(texto, style: Theme.of(context).textTheme.labelSmall),
          ],
        );
    return Card(
      color: esquema.surface.withValues(alpha: 0.92),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            fila(esquema.secondary, Icons.verified, 'Visitado'),
            const SizedBox(height: 4),
            fila(Colors.grey.shade500, Icons.place, 'Por visitar'),
          ],
        ),
      ),
    );
  }
}
