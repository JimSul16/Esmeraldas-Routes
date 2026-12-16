import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../logic/carne.dart';
import 'db_helper.dart';

/// Preferencias del usuario guardadas como clave/valor en SQLite.
class PreferenciasRepository {
  PreferenciasRepository(this._dbHelper);
  final DbHelper _dbHelper;

  static const claveOnboarding = 'onboarding_visto';
  static const claveCategoriasFavoritas = 'categorias_favoritas';
  static const claveModoDemo = 'modo_demo';
  static const claveDemoLugar = 'demo_lugar_id';
  static const claveNumeroPasaporte = 'numero_pasaporte';

  Future<String?> leer(String clave) async {
    final db = await _dbHelper.db;
    final filas = await db.query('preferencias',
        where: 'clave = ?', whereArgs: [clave], limit: 1);
    return filas.isEmpty ? null : filas.first['valor'] as String;
  }

  Future<void> guardar(String clave, String valor) async {
    final db = await _dbHelper.db;
    await db.insert('preferencias', {'clave': clave, 'valor': valor},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> borrar(String clave) async {
    final db = await _dbHelper.db;
    await db.delete('preferencias', where: 'clave = ?', whereArgs: [clave]);
  }

  Future<bool> onboardingVisto() async =>
      (await leer(claveOnboarding)) == 'true';
  Future<void> marcarOnboardingVisto() => guardar(claveOnboarding, 'true');

  Future<List<String>> categoriasFavoritas() async {
    final valor = await leer(claveCategoriasFavoritas);
    if (valor == null) return const [];
    try {
      return List<String>.from(jsonDecode(valor) as List);
    } catch (_) {
      return const [];
    }
  }

  Future<void> guardarCategoriasFavoritas(List<String> ids) =>
      guardar(claveCategoriasFavoritas, jsonEncode(ids));

  Future<bool> modoDemo() async => (await leer(claveModoDemo)) == 'true';
  Future<void> guardarModoDemo(bool activo) =>
      guardar(claveModoDemo, activo.toString());

  Future<String?> demoLugarId() => leer(claveDemoLugar);
  Future<void> guardarDemoLugarId(String? id) =>
      id == null ? borrar(claveDemoLugar) : guardar(claveDemoLugar, id);

  /// Numero de pasaporte local; se crea la primera vez y no cambia.
  Future<String> numeroPasaporte() async {
    final actual = await leer(claveNumeroPasaporte);
    if (numeroPasaporteValido(actual)) return actual!;
    final nuevo = generarNumeroPasaporte();
    await guardar(claveNumeroPasaporte, nuevo);
    return nuevo;
  }
}
