import 'package:flutter/material.dart';

import 'screens/checkin_screen.dart';
import 'screens/detalle_lugar_screen.dart';
import 'screens/puerta_inicio.dart';
import 'screens/lista_categoria_screen.dart';

/// Argumentos de la ruta de detalle.
class ArgsDetalle {
  const ArgsDetalle(this.lugarId, {this.heroTag});
  final String lugarId;
  final String? heroTag;
}

/// Rutas con nombre de la app.
class Rutas {
  static const inicio = '/';
  static const categoria = '/categoria';
  static const detalle = '/detalle';
  static const checkin = '/checkin';

  static Route<dynamic> generar(RouteSettings ajustes) {
    final args = ajustes.arguments;
    final Widget pantalla = switch (ajustes.name) {
      categoria when args is String => ListaCategoriaScreen(categoriaId: args),
      detalle when args is ArgsDetalle => DetalleLugarScreen(args: args),
      detalle when args is String =>
        DetalleLugarScreen(args: ArgsDetalle(args)),
      checkin when args is String => CheckinScreen(lugarId: args),
      _ => const PuertaInicio(),
    };
    return MaterialPageRoute(settings: ajustes, builder: (_) => pantalla);
  }
}
