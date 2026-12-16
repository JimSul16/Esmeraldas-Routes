import 'package:flutter/foundation.dart';

import '../data/preferencias_repository.dart';

/// Preferencias del usuario: onboarding, categorias favoritas y modo demo.
class AjustesProvider extends ChangeNotifier {
  AjustesProvider(this._repo);
  final PreferenciasRepository _repo;

  bool cargado = false;
  bool onboardingVisto = false;
  Set<String> categoriasFavoritas = {};
  bool modoDemo = false;
  String? demoLugarId;

  /// Numero del carne mientras no hay cuenta en la nube.
  String? numeroPasaporteLocal;

  Future<void> cargar() async {
    try {
      onboardingVisto = await _repo.onboardingVisto();
      categoriasFavoritas = (await _repo.categoriasFavoritas()).toSet();
      modoDemo = await _repo.modoDemo();
      demoLugarId = await _repo.demoLugarId();
      numeroPasaporteLocal = await _repo.numeroPasaporte();
    } catch (e) {
      debugPrint('No se pudieron leer las preferencias: $e');
    }
    cargado = true;
    notifyListeners();
  }

  Future<void> completarOnboarding() async {
    onboardingVisto = true;
    notifyListeners();
    await _repo.marcarOnboardingVisto();
  }

  Future<void> alternarCategoriaFavorita(String id) async {
    if (!categoriasFavoritas.remove(id)) categoriasFavoritas.add(id);
    notifyListeners();
    await _repo.guardarCategoriasFavoritas(categoriasFavoritas.toList());
  }

  Future<void> cambiarModoDemo(bool activo, {String? lugarPorDefecto}) async {
    modoDemo = activo;
    if (activo && demoLugarId == null && lugarPorDefecto != null) {
      demoLugarId = lugarPorDefecto;
      await _repo.guardarDemoLugarId(lugarPorDefecto);
    }
    notifyListeners();
    await _repo.guardarModoDemo(activo);
  }

  Future<void> elegirLugarDemo(String id) async {
    demoLugarId = id;
    notifyListeners();
    await _repo.guardarDemoLugarId(id);
  }
}
