import 'dart:async';

import 'package:esmeraldas_explorer/services/cuenta_service.dart';

/// Servicio falso en memoria.
class ServicioCuentaFalso implements ServicioCuenta {
  ServicioCuentaFalso({this.pideConfirmacion = false});

  final bool pideConfirmacion;
  final _cambios = StreamController<UsuarioNube?>.broadcast();
  final cuentas = <String, String>{}; // correo -> contrasena
  UsuarioNube? _actual;
  String? codigoEnviado;

  static const _u =
      UsuarioNube(id: 'u1', correo: 'ana@correo.ec', nombre: 'Ana');

  void _entrar() {
    _actual = _u;
    _cambios.add(_u);
  }

  @override
  UsuarioNube? get actual => _actual;
  @override
  Stream<UsuarioNube?> get cambios => _cambios.stream;

  @override
  Future<bool> registrar(
      {required String nombre,
      required String correo,
      required String contrasena}) async {
    if (cuentas.containsKey(correo)) {
      throw const ErrorCuenta('Ya existe una cuenta con ese correo.');
    }
    cuentas[correo] = contrasena;
    if (pideConfirmacion) {
      codigoEnviado = '123456';
      return false;
    }
    _entrar();
    return true;
  }

  @override
  Future<void> confirmarRegistro(
      {required String correo, required String codigo}) async {
    if (codigo != codigoEnviado) {
      throw const ErrorCuenta('El código venció o no es correcto.');
    }
    _entrar();
  }

  @override
  Future<void> reenviarCodigoRegistro(String correo) async =>
      codigoEnviado = '654321';

  @override
  Future<void> iniciarSesion(
      {required String correo, required String contrasena}) async {
    if (cuentas[correo] != contrasena) {
      throw const ErrorCuenta('Correo o contraseña incorrectos.');
    }
    _entrar();
  }

  @override
  Future<void> enviarCodigoRecuperacion(String correo) async =>
      codigoEnviado = '111111';

  @override
  Future<void> restablecerContrasena(
      {required String correo,
      required String codigo,
      required String nueva}) async {
    if (codigo != codigoEnviado) {
      throw const ErrorCuenta('El código venció o no es correcto.');
    }
    cuentas[correo] = nueva;
  }

  @override
  Future<UsuarioNube?> cargarPerfil() async =>
      _actual?.copiarCon(numeroPasaporte: 'ESM-ABC123');

  @override
  Future<void> cerrarSesion() async {
    _actual = null;
    _cambios.add(null);
  }
}
