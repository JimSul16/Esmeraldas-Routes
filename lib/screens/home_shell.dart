import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/navegacion_provider.dart';
import 'ajustes_screen.dart';
import 'inicio_screen.dart';
import 'mapa_screen.dart';
import 'pasaporte_screen.dart';

/// Contenedor principal con NavigationBar: Inicio, Mapa, Pasaporte, Ajustes.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static Widget _pantalla(int indice) => switch (indice) {
        NavegacionProvider.mapa => const MapaScreen(),
        NavegacionProvider.pasaporte => const PasaporteScreen(),
        NavegacionProvider.ajustes => const AjustesScreen(),
        _ => const InicioScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavegacionProvider>();
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        child: KeyedSubtree(
          key: ValueKey(nav.indice),
          child: _pantalla(nav.indice),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: nav.indice,
        onDestinationSelected: nav.irA,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Pasaporte',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
