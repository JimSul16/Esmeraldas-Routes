import 'recomendador.dart';

/// Clima actual simplificado para la recomendacion de playa (F9).
class ClimaActual {
  const ClimaActual({
    required this.temperaturaC,
    required this.codigoWmo,
    required this.probabilidadLluvia,
  });

  final double temperaturaC;
  final int codigoWmo;

  /// Probabilidad maxima de lluvia del dia (0-100).
  final int probabilidadLluvia;

  ClimaPlaya get climaPlaya =>
      climaPlayaDesde(probabilidadLluvia, codigoWmo);
}

/// Lluvia probable: probabilidad >= 60 % o codigo WMO de precipitacion (>= 51).
/// Buen clima: probabilidad <= 30 % y cielo despejado o parcialmente nublado.
ClimaPlaya climaPlayaDesde(int probabilidadLluvia, int codigoWmo) {
  if (probabilidadLluvia >= 60 || codigoWmo >= 51) return ClimaPlaya.lluvia;
  if (probabilidadLluvia <= 30 && codigoWmo <= 3) return ClimaPlaya.bueno;
  return ClimaPlaya.desconocido;
}

/// Interpreta la respuesta de Open-Meteo /v1/forecast.
ClimaActual climaDesdeJson(Map<String, dynamic> json) {
  final actual = json['current'] as Map<String, dynamic>;
  final diario = json['daily'] as Map<String, dynamic>?;
  final probs = diario?['precipitation_probability_max'] as List?;
  return ClimaActual(
    temperaturaC: (actual['temperature_2m'] as num).toDouble(),
    codigoWmo: (actual['weather_code'] as num).toInt(),
    probabilidadLluvia:
        (probs != null && probs.isNotEmpty && probs.first != null)
            ? (probs.first as num).round()
            : 0,
  );
}

/// Descripcion corta en espanol de un codigo WMO.
String describirCodigoWmo(int codigo) {
  if (codigo == 0) return 'Despejado';
  if (codigo <= 3) return 'Parcialmente nublado';
  if (codigo == 45 || codigo == 48) return 'Neblina';
  if (codigo >= 51 && codigo <= 67) return 'Lluvia';
  if (codigo >= 80 && codigo <= 82) return 'Chubascos';
  if (codigo >= 95) return 'Tormenta';
  return 'Variable';
}
