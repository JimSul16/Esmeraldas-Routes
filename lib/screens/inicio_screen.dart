import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../logic/clima_reglas.dart';
import '../logic/recomendador.dart';
import '../models/lugar.dart';
import '../state/ajustes_provider.dart';
import '../state/clima_provider.dart';
import '../state/estado_carga.dart';
import '../state/lugares_provider.dart';
import '../state/pasaporte_provider.dart';
import '../state/ubicacion_provider.dart';
import '../widgets/chip_categoria.dart';
import '../widgets/estado_cargando.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/tarjeta_lugar.dart';
import '../widgets/tarjeta_permiso.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refrescarEntorno());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Al volver de Ajustes (p. ej. tras activar el GPS) se refresca la ubicacion.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed && mounted) _refrescarEntorno();
  }

  Future<void> _refrescarEntorno() async {
    final ubicacion = context.read<UbicacionProvider>();
    final clima = context.read<ClimaProvider>();
    await ubicacion.actualizar(pedirPermiso: false);
    await clima.cargar(ubicacion.posicion);
  }

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: switch (lugares.estado) {
            EstadoCarga.error => EstadoError(
                key: const ValueKey('error'),
                mensaje: lugares.error ?? 'Error desconocido',
                onReintentar: lugares.cargar,
              ),
            EstadoCarga.listo => lugares.lugares.isEmpty
                ? const EstadoVacio(
                    key: ValueKey('vacio'),
                    icono: Icons.travel_explore,
                    titulo: 'Aún no hay lugares cargados',
                  )
                : _Contenido(
                    key: const ValueKey('contenido'),
                    onRefrescar: () async {
                      await lugares.cargar();
                      await _refrescarEntorno();
                    },
                  ),
            _ => const EstadoCargando(key: ValueKey('cargando')),
          },
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({super.key, required this.onRefrescar});
  final Future<void> Function() onRefrescar;

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    final pasaporte = context.watch<PasaporteProvider>();
    final ubicacion = context.watch<UbicacionProvider>();
    final ajustes = context.watch<AjustesProvider>();
    final clima = context.watch<ClimaProvider>();
    final texto = Theme.of(context).textTheme;
    if (ubicacion.posicion != null) {
      final pos = ubicacion.posicion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.read<ClimaProvider>().cargar(pos);
      });
    }

    final recomendaciones = recomendar(
      lugares: lugares.lugares,
      sellados: pasaporte.sellos,
      categoriasFavoritas: ajustes.categoriasFavoritas,
      posicion: ubicacion.posicion,
      clima: clima.climaPlaya,
    );

    // Destacados: primero sin sello, luego por orden de categoria
    // (playas, naturaleza, historia...) y nombre.
    final ordenCategoria = {
      for (final (i, c) in lugares.categorias.indexed) c.id: i,
    };
    final destacados = [...lugares.lugares]..sort((a, b) {
        final s = (pasaporte.tieneSello(a.id) ? 1 : 0)
            .compareTo(pasaporte.tieneSello(b.id) ? 1 : 0);
        if (s != 0) return s;
        final c = (ordenCategoria[a.categoriaId] ?? 99)
            .compareTo(ordenCategoria[b.categoriaId] ?? 99);
        return c != 0 ? c : a.nombre.compareTo(b.nombre);
      });
    // Uno por categoria para que el carrusel sea variado.
    final vistos = <String>{};
    final variados = <Lugar>{
      for (final l in destacados)
        if (vistos.add(l.categoriaId)) l,
      ...destacados,
    }.toList();

    final cercanos = ubicacion.posicion == null
        ? <Lugar>[]
        : ([...lugares.lugares]
              ..sort((a, b) => ubicacion
                  .distanciaA(a)!
                  .compareTo(ubicacion.distanciaA(b)!)))
            .take(5)
            .toList();

    return RefreshIndicator(
      onRefresh: onRefrescar,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                Text(_saludo(), style: texto.bodyLarge),
                Text('¿Qué exploramos hoy?', style: texto.headlineMedium),
                const SizedBox(height: 16),
                _BotonBuscar(),
                if (ubicacion.modoDemo) ...[
                  const SizedBox(height: 12),
                  const _AvisoDemo(),
                ],
                if (clima.clima != null) ...[
                  const SizedBox(height: 12),
                  _TarjetaClima(clima: clima.clima!),
                ],
              ],
            ),
          ),
          SliverToBoxAdapter(child: _Seccion('Destacados')),
          SliverToBoxAdapter(
            child: _Carrusel(lugares: variados.take(6).toList()),
          ),
          SliverToBoxAdapter(child: _Seccion('Categorías')),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: lugares.categorias.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = lugares.categorias[i];
                  return ChipCategoria(
                    categoria: c,
                    onTap: () => Navigator.pushNamed(
                        context, Rutas.categoria,
                        arguments: c.id),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: _Seccion('Tu siguiente parada')),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: [
                if (ubicacion.posicion == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Sin ubicación: ordenamos por tus categorías favoritas '
                      'y por nombre.',
                      style: texto.bodySmall,
                    ),
                  ),
                if (recomendaciones.isEmpty)
                  const EstadoVacio(
                    icono: Icons.emoji_events,
                    titulo: '¡Sellaste todos los lugares!',
                    mensaje: 'Eres un verdadero embajador de Esmeraldas.',
                  ),
                for (final r in recomendaciones)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TarjetaLugar(
                      lugar: r.lugar,
                      alto: 150,
                      heroTag: 'rec-${r.lugar.id}',
                      subtitulo: r.explicacion,
                      onTap: () => abrirDetalle(context, r.lugar.id,
                          heroTag: 'rec-${r.lugar.id}'),
                    ),
                  ),
              ].animate(interval: 60.ms).fadeIn(duration: 300.ms).slideY(
                  begin: 0.08, curve: Curves.easeOut),
            ),
          ),
          SliverToBoxAdapter(child: _Seccion('Cerca de ti')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.list(
              children: [
                if (ubicacion.cargando && ubicacion.lectura == null)
                  const LinearProgressIndicator()
                else if (ubicacion.lectura != null &&
                    !ubicacion.lectura!.disponible)
                  TarjetaPermiso(
                    lectura: ubicacion.lectura!,
                    onReintentar: () => ubicacion.actualizar(),
                  )
                else
                  for (final l in cercanos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TarjetaLugar(
                        lugar: l,
                        alto: 130,
                        heroTag: 'cerca-${l.id}',
                        distanciaM: ubicacion.distanciaA(l),
                        onTap: () =>
                            abrirDetalle(context, l.id, heroTag: 'cerca-${l.id}'),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _saludo() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Buenos días, viajero';
    if (h < 19) return 'Buenas tardes, viajero';
    return 'Buenas noches, viajero';
  }
}

void abrirDetalle(BuildContext context, String lugarId, {String? heroTag}) {
  Navigator.pushNamed(
    context,
    Rutas.detalle,
    arguments: ArgsDetalle(lugarId, heroTag: heroTag),
  );
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Text(titulo, style: Theme.of(context).textTheme.titleLarge),
      );
}

class _BotonBuscar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showSearch(
          context: context,
          delegate: BuscadorLugares(context.read<LugaresProvider>()),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search),
              SizedBox(width: 12),
              Text('Buscar playas, museos, cantones...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvisoDemo extends StatelessWidget {
  const _AvisoDemo();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: esquema.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.science, size: 18, color: esquema.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Modo demo activo: ubicación simulada',
                style: TextStyle(color: esquema.onTertiaryContainer)),
          ),
        ],
      ),
    );
  }
}

class _TarjetaClima extends StatelessWidget {
  const _TarjetaClima({required this.clima});
  final ClimaActual clima;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (icono, consejo) = switch (clima.climaPlaya) {
      ClimaPlaya.bueno => (Icons.wb_sunny, 'Buen día para la playa'),
      ClimaPlaya.lluvia => (
          Icons.umbrella,
          'Lluvia probable: buen momento para un museo'
        ),
      ClimaPlaya.desconocido => (Icons.cloud, 'Clima variable'),
    };
    return Card(
      color: esquema.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icono, color: esquema.onPrimaryContainer, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${clima.temperaturaC.round()} °C · '
                    '${describirCodigoWmo(clima.codigoWmo)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: esquema.onPrimaryContainer),
                  ),
                  Text(
                    '$consejo · lluvia ${clima.probabilidadLluvia} %',
                    style: TextStyle(color: esquema.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Carrusel extends StatefulWidget {
  const _Carrusel({required this.lugares});
  final List<Lugar> lugares;

  @override
  State<_Carrusel> createState() => _CarruselState();
}

class _CarruselState extends State<_Carrusel> {
  final _controlador = PageController(viewportFraction: 0.84);
  double _pagina = 0;

  @override
  void initState() {
    super.initState();
    _controlador.addListener(() {
      setState(() => _pagina = _controlador.page ?? 0);
    });
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ubicacion = context.watch<UbicacionProvider>();
    return SizedBox(
      height: 240,
      child: PageView.builder(
        controller: _controlador,
        itemCount: widget.lugares.length,
        itemBuilder: (context, i) {
          final lugar = widget.lugares[i];
          final escala = (1 - (_pagina - i).abs() * 0.08).clamp(0.9, 1.0);
          return Transform.scale(
            scale: escala,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TarjetaLugar(
                lugar: lugar,
                alto: 240,
                heroTag: 'carrusel-${lugar.id}',
                distanciaM: ubicacion.distanciaA(lugar),
                onTap: () => abrirDetalle(context, lugar.id,
                    heroTag: 'carrusel-${lugar.id}'),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Busqueda por nombre o canton.
class BuscadorLugares extends SearchDelegate<String?> {
  BuscadorLugares(this._lugares)
      : super(searchFieldLabel: 'Buscar lugar o cantón');

  final LugaresProvider _lugares;

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: 'Borrar',
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        tooltip: 'Volver',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _resultados(context);

  @override
  Widget buildSuggestions(BuildContext context) => _resultados(context);

  Widget _resultados(BuildContext context) {
    if (query.trim().isEmpty) {
      return const EstadoVacio(
        icono: Icons.search,
        titulo: 'Escribe el nombre de un lugar',
        mensaje: 'Por ejemplo: Atacames, Mompiche o museo.',
      );
    }
    final resultados = _lugares.buscar(query);
    if (resultados.isEmpty) {
      return EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Sin resultados para "$query"',
        mensaje: 'Prueba con otro nombre o cantón.',
      );
    }
    return ListView.builder(
      itemCount: resultados.length,
      itemBuilder: (context, i) {
        final l = resultados[i];
        final c = _lugares.categoria(l.categoriaId);
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: c?.colorUi.withValues(alpha: 0.15),
            child: Icon(c?.iconoUi ?? Icons.place, color: c?.colorUi),
          ),
          title: Text(l.nombre),
          subtitle: Text('${c?.nombre ?? ''} · ${l.canton}'),
          onTap: () {
            close(context, l.id);
            abrirDetalle(context, l.id);
          },
        );
      },
    );
  }
}
