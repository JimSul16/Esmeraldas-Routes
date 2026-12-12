import 'package:esmeraldas_explorer/logic/clima_reglas.dart';
import 'package:esmeraldas_explorer/logic/recomendador.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('clima de playa segun probabilidad y codigo', () {
    expect(climaPlayaDesde(10, 0), ClimaPlaya.bueno);
    expect(climaPlayaDesde(70, 2), ClimaPlaya.lluvia);
    expect(climaPlayaDesde(20, 80), ClimaPlaya.lluvia);
    expect(climaPlayaDesde(45, 3), ClimaPlaya.desconocido);
  });

  test('interpreta la respuesta de Open-Meteo', () {
    final c = climaDesdeJson({
      'current': {'temperature_2m': 30.0, 'weather_code': 2},
      'daily': {
        'precipitation_probability_max': [98]
      },
    });
    expect(c.temperaturaC, 30);
    expect(c.probabilidadLluvia, 98);
    expect(c.climaPlaya, ClimaPlaya.lluvia);
  });
}
