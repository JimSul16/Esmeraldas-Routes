import 'dart:async';

import 'package:esmeraldas_explorer/services/cuenta_service.dart';
import 'package:esmeraldas_explorer/state/cuenta_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servicio falso en memoria.
class _Falso implements ServicioCuenta {
  _Falso({this.pideConfirmacion = false});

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

Future<void> _esperar() => Future<void>.delayed(Duration.zero);

void main() {
  test('sin servicio la app queda en modo solo telefono', () async {
    final p = CuentaProvider(null);
    expect(p.estado, EstadoCuenta.sinNube);
    expect(p.hayNube, isFalse);
    expect(await p.iniciarSesion(correo: 'a@b.ec', contrasena: 'x'), isFalse);
  });

  test('registro directo conecta y carga el numero de pasaporte', () async {
    final p = CuentaProvider(_Falso());
    expect(p.estado, EstadoCuenta.invitado);

    final ok = await p.registrar(
        nombre: 'Ana', correo: 'ana@correo.ec', contrasena: 'playa2026');
    await _esperar();
    await _esperar();

    expect(ok, isTrue);
    expect(p.estado, EstadoCuenta.conectado);
    expect(p.usuario!.numeroPasaporte, 'ESM-ABC123');
  });

  test('registro con confirmacion pide el codigo del correo', () async {
    final s = _Falso(pideConfirmacion: true);
    final p = CuentaProvider(s);

    await p.registrar(
        nombre: 'Ana', correo: 'ana@correo.ec', contrasena: 'playa2026');
    expect(p.estado, EstadoCuenta.pendienteConfirmar);
    expect(p.correoPendiente, 'ana@correo.ec');

    expect(await p.confirmarRegistro('000000'), isFalse);
    expect(p.error, contains('código'));

    expect(await p.confirmarRegistro('123456'), isTrue);
    await _esperar();
    expect(p.estado, EstadoCuenta.conectado);
    expect(p.correoPendiente, isNull);
  });

  test('contrasena incorrecta deja el error y no conecta', () async {
    final s = _Falso()..cuentas['ana@correo.ec'] = 'playa2026';
    final p = CuentaProvider(s);

    final ok =
        await p.iniciarSesion(correo: 'ana@correo.ec', contrasena: 'mala1234');
    expect(ok, isFalse);
    expect(p.error, 'Correo o contraseña incorrectos.');
    expect(p.ocupado, isFalse);
    expect(p.estado, EstadoCuenta.invitado);
  });

  test('recuperar contrasena y entrar con la nueva', () async {
    final s = _Falso()..cuentas['ana@correo.ec'] = 'vieja1234';
    final p = CuentaProvider(s);

    await p.enviarCodigoRecuperacion('ana@correo.ec');
    final ok = await p.restablecerContrasena(
        correo: 'ana@correo.ec', codigo: '111111', nueva: 'nueva2026');
    expect(ok, isTrue);
    expect(
        await p.iniciarSesion(correo: 'ana@correo.ec', contrasena: 'nueva2026'),
        isTrue);
  });

  test('cerrar sesion vuelve a invitado', () async {
    final s = _Falso()..cuentas['ana@correo.ec'] = 'playa2026';
    final p = CuentaProvider(s);
    await p.iniciarSesion(correo: 'ana@correo.ec', contrasena: 'playa2026');
    await _esperar();
    expect(p.conectado, isTrue);

    await p.cerrarSesion();
    await _esperar();
    expect(p.estado, EstadoCuenta.invitado);
    expect(p.usuario, isNull);
  });
}
