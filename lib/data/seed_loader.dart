import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

import '../models/categoria.dart';
import '../models/lugar.dart';
import 'db_helper.dart';

/// Resultado de interpretar el JSON inicial.
class DatosSeed {
  const DatosSeed(this.categorias, this.lugares, this.errores);
  final List<Categoria> categorias;
  final List<Lugar> lugares;

  /// Registros omitidos por datos invalidos.
  final List<String> errores;
}

/// Interpreta y valida el JSON de lugares. Los registros invalidos se omiten.
DatosSeed parsearSeed(String json) {
  final raiz = jsonDecode(json);
  if (raiz is! Map<String, dynamic>) {
    throw const FormatException('El JSON debe ser un objeto');
  }
  final errores = <String>[];
  final categorias = <Categoria>[];
  for (final c in (raiz['categorias'] as List? ?? const [])) {
    try {
      categorias.add(Categoria.desdeMapa(Map<String, Object?>.from(c as Map)));
    } catch (e) {
      errores.add('Categoria invalida: $c ($e)');
    }
  }
  final idsCategoria = categorias.map((c) => c.id).toSet();
  final lugares = <Lugar>[];
  final idsLugar = <String>{};
  for (final l in (raiz['lugares'] as List? ?? const [])) {
    try {
      final lugar = Lugar.desdeMapa(Map<String, Object?>.from(l as Map));
      if (lugar.lat < -90 || lugar.lat > 90) {
        errores.add('${lugar.id}: latitud fuera de rango');
      } else if (lugar.lng < -180 || lugar.lng > 180) {
        errores.add('${lugar.id}: longitud fuera de rango');
      } else if (!idsCategoria.contains(lugar.categoriaId)) {
        errores.add('${lugar.id}: categoria ${lugar.categoriaId} no existe');
      } else if (!idsLugar.add(lugar.id)) {
        errores.add('${lugar.id}: id duplicado');
      } else {
        lugares.add(lugar);
      }
    } catch (e) {
      errores.add('Lugar invalido: ${l is Map ? l['id'] : l} ($e)');
    }
  }
  return DatosSeed(categorias, lugares, errores);
}

/// Carga assets/data/lugares.json en la base la primera vez.
class SeedLoader {
  SeedLoader(this._dbHelper, {Future<String> Function()? leerJson})
      : _leerJson =
            leerJson ?? (() => rootBundle.loadString(rutaAsset));

  static const rutaAsset = 'assets/data/lugares.json';

  final DbHelper _dbHelper;
  final Future<String> Function() _leerJson;

  /// Devuelve true si se cargaron datos (base vacia).
  Future<bool> cargarSiVacia() async {
    final db = await _dbHelper.db;
    final total = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM lugares'),
        ) ??
        0;
    if (total > 0) return false;

    final datos = parsearSeed(await _leerJson());
    for (final error in datos.errores) {
      debugPrint('[seed] registro omitido: $error');
    }
    await db.transaction((txn) async {
      final lote = txn.batch();
      for (final c in datos.categorias) {
        lote.insert('categorias', c.aMapa(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final l in datos.lugares) {
        lote.insert('lugares', l.aMapa(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await lote.commit(noResult: true);
    });
    return true;
  }
}
