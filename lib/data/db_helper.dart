import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Apertura de la base SQLite local y creacion del esquema.
class DbHelper {
  DbHelper({this.fabrica, this.ruta});

  static const nombreArchivo = 'esmeraldas_explorer.db';
  static const version = 1;

  /// Fabrica alternativa (tests con sqflite_common_ffi).
  final DatabaseFactory? fabrica;

  /// Ruta alternativa (p. ej. base en memoria).
  final String? ruta;
  Database? _db;

  Future<Database> get db async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final fabrica = this.fabrica ?? databaseFactory;
    final ruta =
        this.ruta ?? p.join(await fabrica.getDatabasesPath(), nombreArchivo);
    return fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => crearEsquema(db),
      ),
    );
  }

  static Future<void> crearEsquema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE categorias (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        icono TEXT NOT NULL,
        color INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE lugares (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        categoria_id TEXT NOT NULL REFERENCES categorias(id),
        canton TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        historia TEXT,
        lat REAL NOT NULL,
        lng REAL NOT NULL,
        imagen_asset TEXT NOT NULL,
        credito_imagen TEXT NOT NULL,
        horario TEXT,
        precio_ref TEXT
      )''');
    await db.execute('''
      CREATE TABLE visitas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lugar_id TEXT NOT NULL REFERENCES lugares(id),
        foto_path TEXT NOT NULL,
        lat REAL NOT NULL,
        lng REAL NOT NULL,
        precision_m REAL NOT NULL,
        distancia_m REAL NOT NULL,
        modo_demo INTEGER NOT NULL DEFAULT 0,
        nota TEXT,
        fecha TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE favoritos (
        lugar_id TEXT PRIMARY KEY REFERENCES lugares(id),
        fecha TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE preferencias (
        clave TEXT PRIMARY KEY,
        valor TEXT NOT NULL
      )''');
  }

  Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }
}
