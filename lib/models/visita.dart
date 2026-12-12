/// Check-in verificado del usuario en un lugar.
class Visita {
  const Visita({
    this.id,
    required this.lugarId,
    required this.fotoPath,
    required this.lat,
    required this.lng,
    required this.precisionM,
    required this.distanciaM,
    required this.fecha,
    this.modoDemo = false,
    this.nota,
  });

  final int? id;
  final String lugarId;

  /// Ruta local de la foto (solo en el dispositivo).
  final String fotoPath;
  final double lat;
  final double lng;
  final double precisionM;
  final double distanciaM;
  final bool modoDemo;
  final String? nota;
  final DateTime fecha;

  factory Visita.desdeMapa(Map<String, Object?> m) => Visita(
        id: m['id'] as int?,
        lugarId: m['lugar_id'] as String,
        fotoPath: m['foto_path'] as String,
        lat: (m['lat'] as num).toDouble(),
        lng: (m['lng'] as num).toDouble(),
        precisionM: (m['precision_m'] as num).toDouble(),
        distanciaM: (m['distancia_m'] as num).toDouble(),
        modoDemo: (m['modo_demo'] as int? ?? 0) == 1,
        nota: m['nota'] as String?,
        fecha: DateTime.parse(m['fecha'] as String),
      );

  Map<String, Object?> aMapa() => {
        if (id != null) 'id': id,
        'lugar_id': lugarId,
        'foto_path': fotoPath,
        'lat': lat,
        'lng': lng,
        'precision_m': precisionM,
        'distancia_m': distanciaM,
        'modo_demo': modoDemo ? 1 : 0,
        'nota': nota,
        'fecha': fecha.toIso8601String(),
      };
}
