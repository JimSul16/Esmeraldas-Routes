import 'package:esmeraldas_explorer/logic/niveles.dart';
import 'package:esmeraldas_explorer/models/lugar.dart';
import 'package:esmeraldas_explorer/models/visita.dart';
import 'package:flutter_test/flutter_test.dart';

Lugar _l(String id, String canton) => Lugar(
      id: id,
      nombre: id,
      categoriaId: 'playa',
      canton: canton,
      descripcion: '',
      lat: 0,
      lng: 0,
      imagenAsset: '',
      creditoImagen: '',
    );

Visita _v(String lugarId) => Visita(
      lugarId: lugarId,
      fotoPath: 'f.jpg',
      lat: 0,
      lng: 0,
      precisionM: 5,
      distanciaM: 5,
      fecha: DateTime(2026),
    );

void main() {
  test('limites de niveles 2/3 y 7/8', () {
    expect(nivelPorSellos(0), Nivel.visitante);
    expect(nivelPorSellos(2), Nivel.visitante);
    expect(nivelPorSellos(3), Nivel.explorador);
    expect(nivelPorSellos(7), Nivel.explorador);
    expect(nivelPorSellos(8), Nivel.embajador);
  });

  test('sellos faltantes para el siguiente nivel', () {
    expect(sellosParaSiguienteNivel(1), 2);
    expect(sellosParaSiguienteNivel(7), 1);
    expect(sellosParaSiguienteNivel(8), isNull);
  });

  test('visitas repetidas a un lugar dan un solo sello', () {
    expect(sellosDesdeVisitas([_v('a'), _v('a'), _v('b')]), {'a', 'b'});
  });

  test('progreso por canton', () {
    final progreso = progresoPorCanton(
      [_l('a', 'Atacames'), _l('b', 'Atacames'), _l('c', 'Muisne')],
      {'a'},
    );
    final atacames = progreso.firstWhere((p) => p.canton == 'Atacames');
    expect(atacames.sellos, 1);
    expect(atacames.total, 2);
    expect(atacames.fraccion, 0.5);
    expect(progreso.firstWhere((p) => p.canton == 'Muisne').fraccion, 0);
  });
}
