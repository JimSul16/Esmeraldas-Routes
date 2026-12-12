import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../state/estado_carga.dart';
import '../state/lugares_provider.dart';
import '../state/ubicacion_provider.dart';
import '../widgets/estado_cargando.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/tarjeta_lugar.dart';
import 'inicio_screen.dart' show abrirDetalle;

/// Lugares de una categoria con filtro por canton.
class ListaCategoriaScreen extends StatefulWidget {
  const ListaCategoriaScreen({super.key, required this.categoriaId});
  final String categoriaId;

  @override
  State<ListaCategoriaScreen> createState() => _ListaCategoriaScreenState();
}

class _ListaCategoriaScreenState extends State<ListaCategoriaScreen> {
  String? _canton;

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugaresProvider>();
    final ubicacion = context.watch<UbicacionProvider>();
    final categoria = lugares.categoria(widget.categoriaId);
    final cantones = lugares.cantonesDe(widget.categoriaId);
    final lista = lugares.porCategoria(widget.categoriaId, canton: _canton);
    if (ubicacion.posicion != null) {
      lista.sort((a, b) =>
          ubicacion.distanciaA(a)!.compareTo(ubicacion.distanciaA(b)!));
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (categoria != null) ...[
              Icon(categoria.iconoUi, color: categoria.colorUi),
              const SizedBox(width: 8),
            ],
            Text(categoria?.nombre ?? 'Lugares'),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: switch (lugares.estado) {
          EstadoCarga.error => EstadoError(
              mensaje: lugares.error ?? '',
              onReintentar: lugares.cargar,
            ),
          EstadoCarga.listo => RefreshIndicator(
              onRefresh: () async {
                await lugares.cargar();
                await ubicacion.actualizar(pedirPermiso: false);
              },
              child: CustomScrollView(
                slivers: [
                  if (cantones.length > 1)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 56,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          children: [
                            _filtro('Todos', null),
                            for (final c in cantones) _filtro(c, c),
                          ],
                        ),
                      ),
                    ),
                  if (lista.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EstadoVacio(
                        icono: categoria?.iconoUi ?? Icons.place,
                        titulo: 'Aún no hay lugares aquí',
                        mensaje: 'Pronto agregaremos más lugares de esta '
                            'categoría.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverList.list(
                        children: [
                          for (final l in lista)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TarjetaLugar(
                                lugar: l,
                                distanciaM: ubicacion.distanciaA(l),
                                onTap: () => abrirDetalle(context, l.id),
                              ),
                            ),
                        ]
                            .animate(interval: 70.ms)
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: 0.1, curve: Curves.easeOut),
                      ),
                    ),
                ],
              ),
            ),
          _ => const EstadoCargando(),
        },
      ),
    );
  }

  Widget _filtro(String etiqueta, String? valor) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(etiqueta),
          selected: _canton == valor,
          onSelected: (_) => setState(() => _canton = valor),
        ),
      );
}
