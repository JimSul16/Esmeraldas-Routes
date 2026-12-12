import '../models/categoria.dart';
import '../models/lugar.dart';
import 'db_helper.dart';

/// Acceso a categorias, lugares y favoritos.
class LugarRepository {
  LugarRepository(this._dbHelper);
  final DbHelper _dbHelper;

  Future<List<Categoria>> obtenerCategorias() async {
    final db = await _dbHelper.db;
    final filas = await db.query('categorias', orderBy: 'rowid');
    return filas.map(Categoria.desdeMapa).toList();
  }

  Future<List<Lugar>> obtenerLugares() async {
    final db = await _dbHelper.db;
    final filas = await db.query('lugares', orderBy: 'nombre COLLATE NOCASE');
    return filas.map(Lugar.desdeMapa).toList();
  }

  Future<Set<String>> obtenerFavoritos() async {
    final db = await _dbHelper.db;
    final filas = await db.query('favoritos', columns: ['lugar_id']);
    return filas.map((f) => f['lugar_id'] as String).toSet();
  }

  /// Marca o desmarca un favorito. Devuelve el nuevo estado.
  Future<bool> alternarFavorito(String lugarId) async {
    final db = await _dbHelper.db;
    final borrados = await db
        .delete('favoritos', where: 'lugar_id = ?', whereArgs: [lugarId]);
    if (borrados > 0) return false;
    await db.insert('favoritos', {
      'lugar_id': lugarId,
      'fecha': DateTime.now().toIso8601String(),
    });
    return true;
  }
}
