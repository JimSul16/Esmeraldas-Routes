import 'dart:math' as math;

/// Radio medio de la Tierra en metros.
const double radioTierraM = 6371000;

/// Punto geografico simple (Dart puro, sin dependencias de paquetes).
class Coordenada {
  const Coordenada(this.lat, this.lng);
  final double lat;
  final double lng;
}

double _aRadianes(double grados) => grados * math.pi / 180;

/// Distancia en metros entre dos puntos usando la formula de haversine.
double distanciaMetros(Coordenada a, Coordenada b) {
  final dLat = _aRadianes(b.lat - a.lat);
  final dLng = _aRadianes(b.lng - a.lng);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_aRadianes(a.lat)) *
          math.cos(_aRadianes(b.lat)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * radioTierraM * math.asin(math.min(1, math.sqrt(h)));
}

/// Desplaza un punto [metros] hacia el norte (usado por el modo demo).
Coordenada desplazarAlNorte(Coordenada origen, double metros) {
  final dLat = metros / radioTierraM * 180 / math.pi;
  return Coordenada(origen.lat + dLat, origen.lng);
}

/// Formatea una distancia en espanol: "350 m", "2,4 km", "120 km".
String formatearDistancia(double metros) {
  if (metros < 1000) return '${metros.round()} m';
  final km = metros / 1000;
  if (km >= 100) return '${km.round()} km';
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}
