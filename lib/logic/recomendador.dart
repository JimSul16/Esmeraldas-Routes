import '../models/lugar.dart';
import 'geo_utils.dart';

/// Pronostico simplificado para la regla de playa (F9, opcional).
enum ClimaPlaya { desconocido, bueno, lluvia }

class Recomendacion {
  const Recomendacion({
    required this.lugar,
    required this.puntaje,
    required this.explicacion,
    this.distanciaM,
  });

  final Lugar lugar;
  final double puntaje;
  final double? distanciaM;
  final String explicacion;
}

/// Regla 6.3 "Tu siguiente parada": puntua lugares sin sello y devuelve el top.
List<Recomendacion> recomendar({
  required Iterable<Lugar> lugares,
  required Set<String> sellados,
  Set<String> categoriasFavoritas = const {},
  Coordenada? posicion,
  ClimaPlaya clima = ClimaPlaya.desconocido,
  int maximo = 3,
}) {
  final candidatos = lugares.where((l) => !sellados.contains(l.id));
  final resultado = <Recomendacion>[];

  for (final lugar in candidatos) {
    final esFavorita = categoriasFavoritas.contains(lugar.categoriaId);
    final esPlaya = lugar.categoriaId == 'playa';
    final partes = <String>[];
    double puntaje = 0;
    double? distancia;

    if (posicion != null) {
      distancia = distanciaMetros(posicion, Coordenada(lugar.lat, lugar.lng));
      puntaje += 100 / (1 + distancia / 1000);
      partes.add('A ${formatearDistancia(distancia)}');
    }
    if (esFavorita) {
      puntaje += 25;
      partes.add('en tu categoría favorita');
    }
    if (esPlaya && clima == ClimaPlaya.bueno) {
      puntaje += 10;
      partes.add('buen clima de playa');
    } else if (esPlaya && clima == ClimaPlaya.lluvia) {
      puntaje -= 15;
      partes.add('posible lluvia');
    }
    if (partes.isEmpty) partes.add('Aún no lo visitas');

    var explicacion = partes.join(' · ');
    explicacion = explicacion[0].toUpperCase() + explicacion.substring(1);
    resultado.add(Recomendacion(
      lugar: lugar,
      puntaje: puntaje,
      distanciaM: distancia,
      explicacion: explicacion,
    ));
  }

  resultado.sort((a, b) {
    final c = b.puntaje.compareTo(a.puntaje);
    return c != 0
        ? c
        : a.lugar.nombre.toLowerCase().compareTo(b.lugar.nombre.toLowerCase());
  });
  return resultado.take(maximo).toList();
}
