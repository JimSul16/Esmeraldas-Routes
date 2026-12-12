import 'package:esmeraldas_explorer/logic/geo_utils.dart';
import 'package:esmeraldas_explorer/logic/recomendador.dart';
import 'package:esmeraldas_explorer/models/lugar.dart';
import 'package:flutter_test/flutter_test.dart';

Lugar _l(String id, String cat, double lat) => Lugar(
      id: id,
      nombre: id,
      categoriaId: cat,
      canton: 'X',
      descripcion: '',
      lat: lat,
      lng: -79.8,
      imagenAsset: '',
      creditoImagen: '',
    );

void main() {
  final lugares = [
    _l('cerca', 'playa', 0.80),
    _l('medio', 'historia', 0.85),
    _l('lejos', 'naturaleza', 1.20),
    _l('muy-lejos', 'historia', 2.00),
  ];
  const yo = Coordenada(0.80, -79.8);

  test('excluye lugares sellados y devuelve maximo 3', () {
    final r = recomendar(lugares: lugares, sellados: {'cerca'}, posicion: yo);
    expect(r.map((e) => e.lugar.id), isNot(contains('cerca')));
    expect(r, hasLength(3));
  });

  test('el mas cercano va primero sin favoritas', () {
    final r = recomendar(lugares: lugares, sellados: {}, posicion: yo);
    expect(r.first.lugar.id, 'cerca');
  });

  test('prioriza categorias favoritas', () {
    final r = recomendar(
      lugares: [_l('a', 'playa', 0.81), _l('b', 'historia', 0.81)],
      sellados: {},
      categoriasFavoritas: {'historia'},
      posicion: yo,
    );
    expect(r.first.lugar.id, 'b');
    expect(r.first.explicacion, contains('en tu categoría favorita'));
    expect(r.first.explicacion, startsWith('A '));
  });

  test('sin ubicacion ordena por favoritas y nombre', () {
    final r = recomendar(
      lugares: lugares,
      sellados: {},
      categoriasFavoritas: {'naturaleza'},
    );
    expect(r.map((e) => e.lugar.id), ['lejos', 'cerca', 'medio']);
    expect(r.first.distanciaM, isNull);
  });

  test('la lluvia baja el puntaje de la playa', () {
    final seco = recomendar(
        lugares: lugares, sellados: {}, posicion: yo, clima: ClimaPlaya.bueno);
    final lluvia = recomendar(
        lugares: lugares, sellados: {}, posicion: yo, clima: ClimaPlaya.lluvia);
    double p(List<Recomendacion> r) =>
        r.firstWhere((e) => e.lugar.id == 'cerca').puntaje;
    expect(p(seco) - p(lluvia), 25);
  });
}
