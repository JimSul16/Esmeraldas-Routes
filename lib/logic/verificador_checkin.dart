import 'geo_utils.dart';

/// Radio maximo para aprobar un check-in.
const double radioAprobacionM = 300;

/// Precision GPS minima aceptada (valores mayores se rechazan).
const double precisionMaximaM = 100;

enum EstadoCheckin { aprobado, muyLejos, precisionInsuficiente }

class ResultadoCheckin {
  const ResultadoCheckin({
    required this.estado,
    required this.distanciaM,
    required this.mensaje,
  });

  final EstadoCheckin estado;
  final double distanciaM;
  final String mensaje;

  bool get aprobado => estado == EstadoCheckin.aprobado;
}

/// Regla de negocio 6.1: decide si un check-in es valido.
ResultadoCheckin verificarCheckin({
  required Coordenada usuario,
  required double precisionM,
  required Coordenada lugar,
}) {
  final distancia = distanciaMetros(usuario, lugar);
  if (precisionM > precisionMaximaM) {
    return ResultadoCheckin(
      estado: EstadoCheckin.precisionInsuficiente,
      distanciaM: distancia,
      mensaje: 'Señal GPS débil, intenta al aire libre',
    );
  }
  if (distancia <= radioAprobacionM) {
    return ResultadoCheckin(
      estado: EstadoCheckin.aprobado,
      distanciaM: distancia,
      mensaje: '¡Ubicación verificada! Estás en el lugar',
    );
  }
  return ResultadoCheckin(
    estado: EstadoCheckin.muyLejos,
    distanciaM: distancia,
    mensaje: 'Estás a ${formatearDistancia(distancia)} del lugar',
  );
}
