import 'dart:convert';
import 'dart:io';

import 'package:esmeraldas_explorer/data/seed_loader.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _lugar(String id,
        {double lat = 0.87, double lng = -79.8, String cat = 'playa'}) =>
    {
      'id': id,
      'nombre': 'Lugar $id',
      'categoria_id': cat,
      'canton': 'Atacames',
      'descripcion': 'desc',
      'lat': lat,
      'lng': lng,
      'imagen_asset': 'assets/images/lugares/$id.jpg',
      'credito_imagen': 'credito',
    };

void main() {
  final categorias = [
    {'id': 'playa', 'nombre': 'Playas', 'icono': 'beach_access', 'color': 1}
  ];

  test('omite lugares con coordenadas, categoria o id invalidos', () {
    final json = jsonEncode({
      'categorias': categorias,
      'lugares': [
        _lugar('ok'),
        _lugar('lat-mala', lat: 120),
        _lugar('lng-mala', lng: -200),
        _lugar('sin-cat', cat: 'volcan'),
        _lugar('ok'),
        {'id': 'incompleto'},
      ],
    });
    final datos = parsearSeed(json);
    expect(datos.lugares.map((l) => l.id), ['ok']);
    expect(datos.errores, hasLength(5));
  });

  test('el JSON del proyecto es valido', () {
    final datos =
        parsearSeed(File('assets/data/lugares.json').readAsStringSync());
    expect(datos.errores, isEmpty);
    expect(datos.lugares, isNotEmpty);
  });

  test('JSON que no es objeto lanza FormatException', () {
    expect(() => parsearSeed('[]'), throwsFormatException);
  });
}
