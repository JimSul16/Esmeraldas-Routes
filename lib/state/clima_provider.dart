import 'package:flutter/foundation.dart';

import '../logic/clima_reglas.dart';
import '../logic/geo_utils.dart';
import '../logic/recomendador.dart';
import '../services/clima_service.dart';
import 'estado_carga.dart';

/// Clima opcional (F9). Si falla, la app sigue sin el ajuste por clima.
class ClimaProvider extends ChangeNotifier {
  ClimaProvider(this._servicio);
  final ClimaService _servicio;

  /// Centro de la ciudad de Esmeraldas, usado si no hay ubicacion.
  static const centroEsmeraldas = Coordenada(0.96, -79.65);

  EstadoCarga estado = EstadoCarga.inicial;
  ClimaActual? clima;
  DateTime? _ultimaConsulta;
  Coordenada? _ultimaPosicion;

  ClimaPlaya get climaPlaya => clima?.climaPlaya ?? ClimaPlaya.desconocido;

  Future<void> cargar(Coordenada? posicion, {bool forzar = false}) async {
    final destino = posicion ?? centroEsmeraldas;
    final reciente = _ultimaConsulta != null &&
        DateTime.now().difference(_ultimaConsulta!) <
            const Duration(minutes: 30);
    // Si el usuario (o el modo demo) se movio mas de 10 km, se vuelve a consultar.
    final semejante = _ultimaPosicion != null &&
        distanciaMetros(_ultimaPosicion!, destino) < 10000;
    if (estado == EstadoCarga.cargando ||
        (reciente && semejante && !forzar)) {
      return;
    }
    estado = EstadoCarga.cargando;
    notifyListeners();
    try {
      clima = await _servicio.obtener(destino);
      _ultimaConsulta = DateTime.now();
      _ultimaPosicion = destino;
      estado = EstadoCarga.listo;
    } catch (e) {
      debugPrint('Clima no disponible: $e');
      estado = EstadoCarga.error;
    }
    notifyListeners();
  }
}
