import 'package:flutter/foundation.dart';

import '../logic/geo_utils.dart';
import '../models/lugar.dart';
import '../services/ubicacion_service.dart';

/// Ultima ubicacion conocida para distancias y recomendaciones.
class UbicacionProvider extends ChangeNotifier {
  UbicacionProvider(this.servicio);

  final UbicacionService servicio;

  LecturaUbicacion? lectura;
  bool cargando = false;
  String? _demoId;

  /// Numero de la ultima solicitud; las respuestas de solicitudes anteriores
  /// se descartan (p. ej. una lectura GPS lenta que llega despues de activar
  /// el modo demo).
  int _solicitud = 0;

  Coordenada? get posicion => lectura?.disponible == true
      ? lectura!.coordenada
      : null;
  bool get modoDemo => servicio.modoDemo;

  /// Lo llama el ProxyProvider cuando cambian los ajustes de modo demo.
  void configurarDemo({required bool activo, Lugar? lugar}) {
    final nuevoId = activo ? lugar?.id : null;
    if (nuevoId == _demoId) return;
    _demoId = nuevoId;
    servicio.configurarDemo(
        nuevoId == null ? null : Coordenada(lugar!.lat, lugar.lng));
    // Se difiere porque el ProxyProvider llama esto durante el build.
    Future.microtask(() => actualizar(pedirPermiso: false));
  }

  Future<LecturaUbicacion> actualizar({
    bool pedirPermiso = true,
    bool precisa = false,
  }) async {
    final id = ++_solicitud;
    cargando = true;
    notifyListeners();
    final nueva =
        await servicio.obtener(pedirPermiso: pedirPermiso, precisa: precisa);
    if (id != _solicitud) return nueva;
    lectura = nueva;
    cargando = false;
    notifyListeners();
    return nueva;
  }

  Future<EstadoUbicacion> solicitarPermiso() async {
    final estado = await servicio.solicitarPermiso();
    if (estado == EstadoUbicacion.ok) await actualizar(pedirPermiso: false);
    return estado;
  }

  double? distanciaA(Lugar lugar) {
    final p = posicion;
    return p == null ? null : distanciaMetros(p, Coordenada(lugar.lat, lugar.lng));
  }

  Future<bool> abrirAjustesApp() => servicio.abrirAjustesApp();
  Future<bool> abrirAjustesUbicacion() => servicio.abrirAjustesUbicacion();
}
