import 'package:esmeraldas_explorer/logic/geo_utils.dart';
import 'package:esmeraldas_explorer/logic/verificador_checkin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lugar = Coordenada(0.8700, -79.8460);

  test('aprobado a 50 m con buena precision', () {
    final r = verificarCheckin(
      usuario: desplazarAlNorte(lugar, 50),
      precisionM: 10,
      lugar: lugar,
    );
    expect(r.estado, EstadoCheckin.aprobado);
    expect(r.distanciaM, closeTo(50, 0.1));
  });

  test('aprobado justo en el limite de 300 m', () {
    final r = verificarCheckin(
      usuario: desplazarAlNorte(lugar, 299.9),
      precisionM: 20,
      lugar: lugar,
    );
    expect(r.estado, EstadoCheckin.aprobado);
  });

  test('muy lejos a 2,4 km con mensaje en km', () {
    final r = verificarCheckin(
      usuario: desplazarAlNorte(lugar, 2400),
      precisionM: 10,
      lugar: lugar,
    );
    expect(r.estado, EstadoCheckin.muyLejos);
    expect(r.mensaje, 'Estás a 2,4 km del lugar');
  });

  test('desde Quito se rechaza por distancia', () {
    final r = verificarCheckin(
      usuario: const Coordenada(-0.1807, -78.4678),
      precisionM: 15,
      lugar: lugar,
    );
    expect(r.estado, EstadoCheckin.muyLejos);
    expect(r.distanciaM, greaterThan(100000));
  });

  test('precision mayor a 100 m se rechaza aunque este cerca', () {
    final r = verificarCheckin(usuario: lugar, precisionM: 150, lugar: lugar);
    expect(r.estado, EstadoCheckin.precisionInsuficiente);
    expect(r.mensaje, contains('Señal GPS débil'));
  });
}
