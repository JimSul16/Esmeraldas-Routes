import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/ajustes_provider.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';

/// Decide entre pantalla de carga, onboarding y la app principal.
class PuertaInicio extends StatelessWidget {
  const PuertaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final ajustes = context.watch<AjustesProvider>();
    final Widget hijo;
    if (!ajustes.cargado) {
      hijo = const Scaffold(
        key: ValueKey('carga'),
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (!ajustes.onboardingVisto) {
      hijo = const OnboardingScreen(key: ValueKey('onboarding'));
    } else {
      hijo = const HomeShell(key: ValueKey('home'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: hijo,
    );
  }
}
