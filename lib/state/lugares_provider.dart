import 'package:flutter/foundation.dart';

import '../data/lugar_repository.dart';
import '../data/seed_loader.dart';
import '../models/categoria.dart';
import '../models/lugar.dart';
import 'estado_carga.dart';

/// Catalogo de lugares, categorias y favoritos.
class LugaresProvider extends ChangeNotifier {
  LugaresProvider(this._repo, this._seed);

  final LugarRepository _repo;
  final SeedLoader _seed;

  EstadoCarga estado = EstadoCarga.inicial;
  String? error;
  List<Categoria> categorias = const [];
  List<Lugar> lugares = const [];
  Set<String> favoritos = {};

  Map<String, Lugar> _porId = {};
  Map<String, Categoria> _categoriaPorId = {};

  Future<void> cargar() async {
    estado = EstadoCarga.cargando;
    error = null;
    notifyListeners();
    try {
      await _seed.cargarSiVacia();
      categorias = await _repo.obtenerCategorias();
      lugares = await _repo.obtenerLugares();
      favoritos = await _repo.obtenerFavoritos();
      _porId = {for (final l in lugares) l.id: l};
      _categoriaPorId = {for (final c in categorias) c.id: c};
      estado = EstadoCarga.listo;
    } catch (e, st) {
      debugPrint('Error cargando lugares: $e\n$st');
      error = 'No se pudieron cargar los lugares. Intenta de nuevo.';
      estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  Lugar? porId(String? id) => id == null ? null : _porId[id];
  Categoria? categoria(String id) => _categoriaPorId[id];

  List<Lugar> porCategoria(String categoriaId, {String? canton}) => lugares
      .where((l) =>
          l.categoriaId == categoriaId && (canton == null || l.canton == canton))
      .toList();

  List<String> cantonesDe(String categoriaId) =>
      porCategoria(categoriaId).map((l) => l.canton).toSet().toList()..sort();

  List<String> get cantones =>
      lugares.map((l) => l.canton).toSet().toList()..sort();

  /// Busqueda por nombre o canton, sin distinguir tildes ni mayusculas.
  List<Lugar> buscar(String texto) {
    final q = normalizar(texto.trim());
    if (q.isEmpty) return const [];
    return lugares
        .where((l) =>
            normalizar(l.nombre).contains(q) ||
            normalizar(l.canton).contains(q))
        .toList();
  }

  bool esFavorito(String id) => favoritos.contains(id);

  Future<void> alternarFavorito(String id) async {
    // Actualizacion optimista: la UI responde al instante.
    final antes = Set<String>.from(favoritos);
    if (!favoritos.remove(id)) favoritos.add(id);
    notifyListeners();
    try {
      await _repo.alternarFavorito(id);
    } catch (e) {
      favoritos = antes;
      notifyListeners();
      rethrow;
    }
  }

  static String normalizar(String s) {
    const con = 'áéíóúüñÁÉÍÓÚÜÑ';
    const sin = 'aeiouunAEIOUUN';
    final buffer = StringBuffer();
    for (final ch in s.split('')) {
      final i = con.indexOf(ch);
      buffer.write(i >= 0 ? sin[i] : ch);
    }
    return buffer.toString().toLowerCase();
  }
}
