import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../logic/geo_utils.dart';

enum EstadoUbicacion {
  ok,
  servicioApagado,
  permisoDenegado,
  permisoDenegadoSiempre,
  error,
}

/// Resultado de pedir la posicion actual.
class LecturaUbicacion {
  const LecturaUbicacion._(
    this.estado, {
    this.coordenada,
    this.precisionM,
    this.demo = false,
    this.mensaje,
  });

  const LecturaUbicacion.ok(
    Coordenada coordenada,
    double precisionM, {
    bool demo = false,
  }) : this._(
          EstadoUbicacion.ok,
          coordenada: coordenada,
          precisionM: precisionM,
          demo: demo,
        );

  const LecturaUbicacion.falla(EstadoUbicacion estado, {String? mensaje})
      : this._(estado, mensaje: mensaje);

  final EstadoUbicacion estado;
  final Coordenada? coordenada;
  final double? precisionM;
  final bool demo;
  final String? mensaje;

  bool get disponible => estado == EstadoUbicacion.ok && coordenada != null;
}

/// Envuelve geolocator: permisos, servicio activo, posicion y modo demo.
class UbicacionService {
  /// Si no es null, el modo demo esta activo y se simula estar cerca de aqui.
  Coordenada? _destinoDemo;

  /// Desplazamiento del modo demo respecto al lugar elegido (seccion 6.4).
  static const desplazamientoDemoM = 50.0;
  static const precisionDemoM = 10.0;

  bool get modoDemo => _destinoDemo != null;

  void configurarDemo(Coordenada? destino) => _destinoDemo = destino;

  /// Estado del permiso sin pedirlo.
  Future<EstadoUbicacion> revisarPermiso() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return EstadoUbicacion.servicioApagado;
    }
    return _mapearPermiso(await Geolocator.checkPermission());
  }

  /// Pide el permiso de ubicacion (usado en onboarding).
  Future<EstadoUbicacion> solicitarPermiso() async {
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    return _mapearPermiso(permiso);
  }

  EstadoUbicacion _mapearPermiso(LocationPermission permiso) {
    switch (permiso) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return EstadoUbicacion.ok;
      case LocationPermission.deniedForever:
        return EstadoUbicacion.permisoDenegadoSiempre;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return EstadoUbicacion.permisoDenegado;
    }
  }

  /// Obtiene la posicion actual o el motivo por el que no se pudo.
  ///
  /// [precisa] usa el proveedor fusionado de Google (mas exacto, pero puede
  /// mostrar el aviso de "Precision de ubicacion"); se reserva para el
  /// check-in. Las lecturas automaticas usan el GPS de Android directamente
  /// para no repetir ese aviso.
  Future<LecturaUbicacion> obtener({
    bool pedirPermiso = true,
    bool precisa = false,
  }) async {
    final demo = _destinoDemo;
    if (demo != null) {
      return LecturaUbicacion.ok(
        desplazarAlNorte(demo, desplazamientoDemoM),
        precisionDemoM,
        demo: true,
      );
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LecturaUbicacion.falla(EstadoUbicacion.servicioApagado);
      }
      final estado =
          pedirPermiso ? await solicitarPermiso() : await revisarPermiso();
      if (estado != EstadoUbicacion.ok) {
        return LecturaUbicacion.falla(estado);
      }
      Position posicion;
      try {
        posicion = await Geolocator.getCurrentPosition(
          locationSettings: _ajustes(precisa),
        );
      } on TimeoutException {
        final ultima = await Geolocator.getLastKnownPosition();
        if (ultima == null) {
          return const LecturaUbicacion.falla(
            EstadoUbicacion.error,
            mensaje: 'No se obtuvo señal GPS a tiempo. Intenta al aire libre.',
          );
        }
        posicion = ultima;
      }
      return LecturaUbicacion.ok(
        Coordenada(posicion.latitude, posicion.longitude),
        posicion.accuracy,
      );
    } on LocationServiceDisabledException {
      return const LecturaUbicacion.falla(EstadoUbicacion.servicioApagado);
    } on PermissionDeniedException {
      return const LecturaUbicacion.falla(EstadoUbicacion.permisoDenegado);
    } catch (e) {
      return LecturaUbicacion.falla(
        EstadoUbicacion.error,
        mensaje: 'No se pudo leer la ubicación ($e)',
      );
    }
  }

  LocationSettings _ajustes(bool precisa) {
    const limite = Duration(seconds: 20);
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: limite,
        forceLocationManager: !precisa,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: limite,
    );
  }

  Future<bool> abrirAjustesApp() => Geolocator.openAppSettings();
  Future<bool> abrirAjustesUbicacion() => Geolocator.openLocationSettings();
}
