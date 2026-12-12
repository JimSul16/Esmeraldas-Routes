import 'package:flutter/foundation.dart';

/// Pestana activa del HomeShell y lugar a enfocar en el mapa.
class NavegacionProvider extends ChangeNotifier {
  static const inicio = 0;
  static const mapa = 1;
  static const pasaporte = 2;
  static const ajustes = 3;

  int indice = inicio;
  String? lugarEnfocado;

  void irA(int nuevo) {
    if (nuevo == indice) return;
    indice = nuevo;
    notifyListeners();
  }

  void verEnMapa(String lugarId) {
    lugarEnfocado = lugarId;
    indice = mapa;
    notifyListeners();
  }

  /// El mapa consume el enfoque una sola vez.
  String? tomarLugarEnfocado() {
    final id = lugarEnfocado;
    lugarEnfocado = null;
    return id;
  }
}
