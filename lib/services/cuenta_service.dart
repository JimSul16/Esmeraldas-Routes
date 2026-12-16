import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/validaciones_cuenta.dart';

/// Usuario con sesion iniciada en la nube.
class UsuarioNube {
  const UsuarioNube({
    required this.id,
    required this.correo,
    required this.nombre,
    this.numeroPasaporte,
  });

  final String id;
  final String correo;
  final String nombre;

  /// Numero tipo ESM-4F2A91; llega del perfil (puede tardar en cargarse).
  final String? numeroPasaporte;

  UsuarioNube copiarCon({String? nombre, String? numeroPasaporte}) =>
      UsuarioNube(
        id: id,
        correo: correo,
        nombre: nombre ?? this.nombre,
        numeroPasaporte: numeroPasaporte ?? this.numeroPasaporte,
      );
}

/// Error de cuenta con mensaje listo para mostrar.
class ErrorCuenta implements Exception {
  const ErrorCuenta(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Operaciones de cuenta. Se define como interfaz para poder probar
/// el provider sin conexion.
abstract class ServicioCuenta {
  UsuarioNube? get actual;
  Stream<UsuarioNube?> get cambios;

  /// Devuelve true si la cuenta quedo activa; false si falta confirmar
  /// el correo con un codigo.
  Future<bool> registrar(
      {required String nombre,
      required String correo,
      required String contrasena});
  Future<void> confirmarRegistro(
      {required String correo, required String codigo});
  Future<void> reenviarCodigoRegistro(String correo);
  Future<void> iniciarSesion(
      {required String correo, required String contrasena});
  Future<void> enviarCodigoRecuperacion(String correo);
  Future<void> restablecerContrasena(
      {required String correo,
      required String codigo,
      required String nueva});
  Future<UsuarioNube?> cargarPerfil();
  Future<void> cerrarSesion();
}

/// Implementacion con Supabase Auth y la tabla perfiles.
class SupabaseCuentaService implements ServicioCuenta {
  SupabaseCuentaService(this._cliente);
  final SupabaseClient _cliente;

  GoTrueClient get _auth => _cliente.auth;

  static UsuarioNube? _desde(User? u) {
    if (u == null) return null;
    final nombre = (u.userMetadata?['nombre'] as String?)?.trim();
    return UsuarioNube(
      id: u.id,
      correo: u.email ?? '',
      nombre: (nombre == null || nombre.isEmpty) ? 'Viajero' : nombre,
    );
  }

  @override
  UsuarioNube? get actual => _desde(_auth.currentUser);

  @override
  Stream<UsuarioNube?> get cambios =>
      _auth.onAuthStateChange.map((e) => _desde(e.session?.user));

  Future<T> _proteger<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on AuthException catch (e) {
      throw ErrorCuenta(mensajeErrorCuenta(
        codigo: e.code,
        mensaje: e.message,
        estadoHttp: int.tryParse(e.statusCode ?? ''),
      ));
    } on PostgrestException catch (e) {
      throw ErrorCuenta(mensajeErrorCuenta(mensaje: e.message));
    } catch (e) {
      throw ErrorCuenta(mensajeErrorCuenta(mensaje: e.toString()));
    }
  }

  @override
  Future<bool> registrar(
          {required String nombre,
          required String correo,
          required String contrasena}) =>
      _proteger(() async {
        final r = await _auth.signUp(
          email: correo.trim(),
          password: contrasena,
          data: {'nombre': nombre.trim()},
        );
        // Con "Confirm email" activo, Supabase no devuelve sesion.
        return r.session != null;
      });

  @override
  Future<void> confirmarRegistro(
          {required String correo, required String codigo}) =>
      _proteger(() => _auth.verifyOTP(
          email: correo.trim(), token: codigo.trim(), type: OtpType.signup));

  @override
  Future<void> reenviarCodigoRegistro(String correo) => _proteger(
      () => _auth.resend(email: correo.trim(), type: OtpType.signup));

  @override
  Future<void> iniciarSesion(
          {required String correo, required String contrasena}) =>
      _proteger(() => _auth.signInWithPassword(
          email: correo.trim(), password: contrasena));

  @override
  Future<void> enviarCodigoRecuperacion(String correo) =>
      _proteger(() => _auth.resetPasswordForEmail(correo.trim()));

  @override
  Future<void> restablecerContrasena(
          {required String correo,
          required String codigo,
          required String nueva}) =>
      _proteger(() async {
        await _auth.verifyOTP(
            email: correo.trim(),
            token: codigo.trim(),
            type: OtpType.recovery);
        await _auth.updateUser(UserAttributes(password: nueva));
      });

  @override
  Future<UsuarioNube?> cargarPerfil() => _proteger(() async {
        final base = actual;
        if (base == null) return null;
        final fila = await _cliente
            .from('perfiles')
            .select('nombre, numero_pasaporte')
            .eq('id', base.id)
            .maybeSingle();
        if (fila == null) return base;
        return base.copiarCon(
          nombre: fila['nombre'] as String?,
          numeroPasaporte: fila['numero_pasaporte'] as String?,
        );
      });

  @override
  Future<void> cerrarSesion() => _proteger(() => _auth.signOut());
}
