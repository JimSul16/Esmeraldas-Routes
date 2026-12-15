import 'dart:async';

import 'package:esmeraldas_explorer/logic/geo_utils.dart';
import 'package:esmeraldas_explorer/services/ubicacion_service.dart';
import 'package:esmeraldas_explorer/state/ubicacion_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servicio falso: la primera lectura (GPS real) tarda; las demas son al instante.
class _ServicioLento extends UbicacionService {
  final lenta = Completer<LecturaUbicacion>();
  int llamadas = 0;

  @override
  Future<LecturaUbicacion> obtener({
    bool pedirPermiso = true,
    bool precisa = false,
  }) {
    llamadas++;
    if (llamadas == 1) return lenta.future;
    return Future.value(
        const LecturaUbicacion.ok(Coordenada(0.989, -79.664), 10, demo: true));
  }
}

void main() {
  test('una lectura lenta no sobrescribe una mas reciente', () async {
    final servicio = _ServicioLento();
    final provider = UbicacionProvider(servicio);

    final primera = provider.actualizar();
    await provider.actualizar();
    servicio.lenta
        .complete(const LecturaUbicacion.ok(Coordenada(37.4, -122.1), 5));
    await primera;

    expect(provider.lectura!.demo, isTrue);
    expect(provider.posicion!.lat, closeTo(0.989, 1e-9));
    expect(provider.cargando, isFalse);
  });
}
