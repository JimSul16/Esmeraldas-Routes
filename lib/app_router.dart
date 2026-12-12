import 'package:flutter/material.dart';

import 'screens/home_shell.dart';

/// Rutas con nombre de la app.
class Rutas {
  static const onboarding = '/onboarding';
  static const inicio = '/';
  static const categoria = '/categoria';
  static const detalle = '/detalle';
  static const checkin = '/checkin';

  static Route<dynamic> generar(RouteSettings ajustes) {
    switch (ajustes.name) {
      case inicio:
      default:
        return MaterialPageRoute(
          settings: ajustes,
          builder: (_) => const HomeShell(),
        );
    }
  }
}
