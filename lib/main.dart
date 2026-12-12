import 'package:flutter/material.dart';

import 'app_router.dart';
import 'theme.dart';

void main() {
  runApp(const EsmeraldasExplorerApp());
}

class EsmeraldasExplorerApp extends StatelessWidget {
  const EsmeraldasExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Esmeraldas Explorer',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro(),
      darkTheme: TemaApp.oscuro(),
      initialRoute: Rutas.inicio,
      onGenerateRoute: Rutas.generar,
    );
  }
}
