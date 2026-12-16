import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/cuenta_service.dart';

enum EstadoCuenta {
  /// La app se compilo sin Supabase: todo queda en el telefono.
  sinNube,

  /// Hay nube, pero el usuario no inicio sesion.
  invitado,

  /// Se registro y falta escribir el codigo del correo.
  pendienteConfirmar,

  conectado,
}

/// Estado de la cuenta del usuario.
class CuentaProvider extends ChangeNotifier {
  CuentaProvider(this._servicio) {
    final s = _servicio;
    if (s == null) {
      estado = EstadoCuenta.sinNube;
      return;
    }
    _fijarUsuario(s.actual);
    _sub = s.cambios.listen(_fijarUsuario);
  }

  final ServicioCuenta? _servicio;
  StreamSubscription<UsuarioNube?>? _sub;

  EstadoCuenta estado = EstadoCuenta.invitado;
  UsuarioNube? usuario;
  bool ocupado = false;
  String? error;

  /// Correo que espera el codigo de confirmacion.
  String? correoPendiente;

  bool get hayNube => estado != EstadoCuenta.sinNube;
  bool get conectado => estado == EstadoCuenta.conectado;

  void _fijarUsuario(UsuarioNube? u) {
    final antes = usuario?.id;
    if (u == null) {
      usuario = null;
      if (estado == EstadoCuenta.conectado) estado = EstadoCuenta.invitado;
    } else {
      // Conserva los datos del perfil si es el mismo usuario.
      usuario = (antes == u.id && usuario != null) ? usuario : u;
      estado = EstadoCuenta.conectado;
      correoPendiente = null;
      if (antes != u.id) unawaited(_cargarPerfil());
    }
    notifyListeners();
  }

  Future<void> _cargarPerfil() async {
    try {
      final p = await _servicio!.cargarPerfil();
      if (p != null && p.id == usuario?.id) {
        usuario = p;
        notifyListeners();
      }
    } on ErrorCuenta catch (e) {
      debugPrint('Perfil no disponible: $e');
    }
  }

  /// Ejecuta una accion mostrando "ocupado" y guardando el error.
  /// Devuelve true si salio bien.
  Future<bool> _ejecutar(Future<void> Function(ServicioCuenta s) accion) async {
    final s = _servicio;
    if (s == null || ocupado) return false;
    ocupado = true;
    error = null;
    notifyListeners();
    try {
      await accion(s);
      return true;
    } on ErrorCuenta catch (e) {
      error = e.mensaje;
      return false;
    } finally {
      ocupado = false;
      notifyListeners();
    }
  }

  void limpiarError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<bool> registrar(
          {required String nombre,
          required String correo,
          required String contrasena}) =>
      _ejecutar((s) async {
        final activa = await s.registrar(
            nombre: nombre, correo: correo, contrasena: contrasena);
        if (!activa) {
          correoPendiente = correo.trim();
          estado = EstadoCuenta.pendienteConfirmar;
        }
      });

  Future<bool> confirmarRegistro(String codigo) => _ejecutar((s) =>
      s.confirmarRegistro(correo: correoPendiente ?? '', codigo: codigo));

  Future<bool> reenviarCodigoRegistro() =>
      _ejecutar((s) => s.reenviarCodigoRegistro(correoPendiente ?? ''));

  /// Vuelve al formulario si el usuario quiere cambiar el correo.
  void cancelarConfirmacion() {
    correoPendiente = null;
    if (estado == EstadoCuenta.pendienteConfirmar) {
      estado = EstadoCuenta.invitado;
    }
    notifyListeners();
  }

  Future<bool> iniciarSesion(
          {required String correo, required String contrasena}) =>
      _ejecutar(
          (s) => s.iniciarSesion(correo: correo, contrasena: contrasena));

  Future<bool> enviarCodigoRecuperacion(String correo) =>
      _ejecutar((s) => s.enviarCodigoRecuperacion(correo));

  Future<bool> restablecerContrasena(
          {required String correo,
          required String codigo,
          required String nueva}) =>
      _ejecutar((s) => s.restablecerContrasena(
          correo: correo, codigo: codigo, nueva: nueva));

  Future<bool> cerrarSesion() => _ejecutar((s) => s.cerrarSesion());

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
