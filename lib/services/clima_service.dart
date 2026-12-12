import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logic/clima_reglas.dart';
import '../logic/geo_utils.dart';

/// Consulta Open-Meteo (sin API key). Solo se envian coordenadas redondeadas.
class ClimaService {
  ClimaService({http.Client? cliente}) : _cliente = cliente ?? http.Client();
  final http.Client _cliente;

  Future<ClimaActual> obtener(Coordenada c) async {
    // Se redondea a 2 decimales (~1 km) para no enviar la ubicacion exacta.
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': c.lat.toStringAsFixed(2),
      'longitude': c.lng.toStringAsFixed(2),
      'current': 'temperature_2m,weather_code',
      'daily': 'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '1',
    });
    final respuesta =
        await _cliente.get(uri).timeout(const Duration(seconds: 10));
    if (respuesta.statusCode != 200) {
      throw http.ClientException('HTTP ${respuesta.statusCode}', uri);
    }
    return climaDesdeJson(
        jsonDecode(respuesta.body) as Map<String, dynamic>);
  }
}
