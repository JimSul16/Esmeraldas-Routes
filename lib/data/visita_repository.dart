import '../models/visita.dart';
import 'db_helper.dart';

/// Acceso a las visitas (check-ins) guardadas en el dispositivo.
class VisitaRepository {
  VisitaRepository(this._dbHelper);
  final DbHelper _dbHelper;

  Future<Visita> insertar(Visita visita) async {
    final db = await _dbHelper.db;
    final id = await db.insert('visitas', visita.aMapa());
    return Visita.desdeMapa({...visita.aMapa(), 'id': id});
  }

  /// Todas las visitas, de la mas reciente a la mas antigua.
  Future<List<Visita>> obtenerTodas() async {
    final db = await _dbHelper.db;
    final filas = await db.query('visitas', orderBy: 'fecha DESC, id DESC');
    return filas.map(Visita.desdeMapa).toList();
  }

  Future<void> eliminar(int id) async {
    final db = await _dbHelper.db;
    await db.delete('visitas', where: 'id = ?', whereArgs: [id]);
  }
}
