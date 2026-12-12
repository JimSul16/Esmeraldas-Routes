import 'package:esmeraldas_explorer/logic/geo_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('1 grado de latitud mide 2*pi*R/360 metros', () {
    final d = distanciaMetros(const Coordenada(0, 0), const Coordenada(1, 0));
    expect(d, closeTo(111194.93, 0.5));
  });

  test('1 grado de longitud en el ecuador mide lo mismo', () {
    final d =
        distanciaMetros(const Coordenada(0, -79), const Coordenada(0, -80));
    expect(d, closeTo(111194.93, 0.5));
  });

  test('distancia a si mismo es cero', () {
    const p = Coordenada(0.87, -79.84);
    expect(distanciaMetros(p, p), 0);
  });

  test('desplazar 50 m al norte da 50 m de distancia', () {
    const p = Coordenada(0.87, -79.84);
    expect(distanciaMetros(p, desplazarAlNorte(p, 50)), closeTo(50, 0.01));
  });

  test('formato de distancia', () {
    expect(formatearDistancia(349.6), '350 m');
    expect(formatearDistancia(2400), '2,4 km');
    expect(formatearDistancia(186000), '186 km');
  });
}
