import 'dart:convert';

import 'package:esmeraldas_explorer/data/db_helper.dart';
import 'package:esmeraldas_explorer/data/lugar_repository.dart';
import 'package:esmeraldas_explorer/data/preferencias_repository.dart';
import 'package:esmeraldas_explorer/data/seed_loader.dart';
import 'package:esmeraldas_explorer/data/visita_repository.dart';
import 'package:esmeraldas_explorer/models/visita.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late DbHelper helper;

  final json = jsonEncode({
    'categorias': [
      {'id': 'playa', 'nombre': 'Playas', 'icono': 'beach_access', 'color': 1}
    ],
    'lugares': [
      {
        'id': 'a',
        'nombre': 'Atacames',
        'categoria_id': 'playa',
        'canton': 'Atacames',
        'descripcion': 'd',
        'lat': 0.87,
        'lng': -79.84,
        'imagen_asset': 'x.jpg',
        'credito_imagen': 'c',
      }
    ],
  });

  setUp(() async {
    await databaseFactoryFfi.deleteDatabase(inMemoryDatabasePath);
    helper = DbHelper(fabrica: databaseFactoryFfi, ruta: inMemoryDatabasePath);
  });

  tearDown(() => helper.cerrar());

  test('el seed se carga solo una vez', () async {
    final seed = SeedLoader(helper, leerJson: () async => json);
    expect(await seed.cargarSiVacia(), isTrue);
    expect(await seed.cargarSiVacia(), isFalse);
    final repo = LugarRepository(helper);
    expect((await repo.obtenerLugares()).single.nombre, 'Atacames');
    expect((await repo.obtenerCategorias()).single.id, 'playa');
  });

  test('favoritos se alternan', () async {
    await SeedLoader(helper, leerJson: () async => json).cargarSiVacia();
    final repo = LugarRepository(helper);
    expect(await repo.alternarFavorito('a'), isTrue);
    expect(await repo.obtenerFavoritos(), {'a'});
    expect(await repo.alternarFavorito('a'), isFalse);
    expect(await repo.obtenerFavoritos(), isEmpty);
  });

  test('visitas se guardan con modo demo', () async {
    await SeedLoader(helper, leerJson: () async => json).cargarSiVacia();
    final repo = VisitaRepository(helper);
    final v = await repo.insertar(Visita(
      lugarId: 'a',
      fotoPath: '/fotos/1.jpg',
      lat: 0.87,
      lng: -79.84,
      precisionM: 10,
      distanciaM: 50,
      modoDemo: true,
      fecha: DateTime(2026, 12, 12),
    ));
    expect(v.id, isNotNull);
    final todas = await repo.obtenerTodas();
    expect(todas.single.modoDemo, isTrue);
  });

  test('preferencias tipadas', () async {
    final prefs = PreferenciasRepository(helper);
    expect(await prefs.onboardingVisto(), isFalse);
    await prefs.marcarOnboardingVisto();
    expect(await prefs.onboardingVisto(), isTrue);
    await prefs.guardarCategoriasFavoritas(['playa', 'historia']);
    expect(await prefs.categoriasFavoritas(), ['playa', 'historia']);
    await prefs.guardarDemoLugarId('a');
    expect(await prefs.demoLugarId(), 'a');
    await prefs.guardarDemoLugarId(null);
    expect(await prefs.demoLugarId(), isNull);
  });
}
