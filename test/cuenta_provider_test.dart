import 'package:esmeraldas_explorer/state/cuenta_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/servicio_cuenta_falso.dart';

Future<void> _esperar() => Future<void>.delayed(Duration.zero);

void main() {
  test('sin servicio la app queda en modo solo telefono', () async {
    final p = CuentaProvider(null);
    expect(p.estado, EstadoCuenta.sinNube);
    expect(p.hayNube, isFalse);
    expect(await p.iniciarSesion(correo: 'a@b.ec', contrasena: 'x'), isFalse);
  });

  test('registro directo conecta y carga el numero de pasaporte', () async {
    final p = CuentaProvider(ServicioCuentaFalso());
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
    final s = ServicioCuentaFalso(pideConfirmacion: true);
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
    final s = ServicioCuentaFalso()..cuentas['ana@correo.ec'] = 'playa2026';
    final p = CuentaProvider(s);

    final ok =
        await p.iniciarSesion(correo: 'ana@correo.ec', contrasena: 'mala1234');
    expect(ok, isFalse);
    expect(p.error, 'Correo o contraseña incorrectos.');
    expect(p.ocupado, isFalse);
    expect(p.estado, EstadoCuenta.invitado);
  });

  test('recuperar contrasena y entrar con la nueva', () async {
    final s = ServicioCuentaFalso()..cuentas['ana@correo.ec'] = 'vieja1234';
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
    final s = ServicioCuentaFalso()..cuentas['ana@correo.ec'] = 'playa2026';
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
