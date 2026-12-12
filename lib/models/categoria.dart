import 'package:flutter/material.dart';

/// Categoria turistica (playa, naturaleza, historia, hotel, gastronomia).
class Categoria {
  const Categoria({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
  });

  final String id;
  final String nombre;

  /// Nombre del icono de Material (p. ej. 'beach_access').
  final String icono;

  /// Color ARGB.
  final int color;

  Color get colorUi => Color(color);

  /// Mapa explicito para no depender de reflexion y permitir tree shaking.
  static const Map<String, IconData> _iconos = {
    'beach_access': Icons.beach_access,
    'forest': Icons.forest,
    'park': Icons.park,
    'account_balance': Icons.account_balance,
    'museum': Icons.museum,
    'hotel': Icons.hotel,
    'restaurant': Icons.restaurant,
    'ramen_dining': Icons.ramen_dining,
  };

  IconData get iconoUi => _iconos[icono] ?? Icons.place;

  factory Categoria.desdeMapa(Map<String, Object?> m) => Categoria(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        icono: m['icono'] as String,
        color: (m['color'] as num).toInt(),
      );

  Map<String, Object?> aMapa() => {
        'id': id,
        'nombre': nombre,
        'icono': icono,
        'color': color,
      };
}
