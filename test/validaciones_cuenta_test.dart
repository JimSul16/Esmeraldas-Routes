import 'package:esmeraldas_explorer/logic/validaciones_cuenta.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validarCorreo', () {
    test('acepta un correo normal', () {
      expect(validarCorreo('viajero@correo.ec'), isNull);
      expect(validarCorreo('  a.b+c@dominio.com  '), isNull);
    });
    test('rechaza vacio y formatos invalidos', () {
      expect(validarCorreo(''), isNotNull);
      expect(validarCorreo('sinarroba.com'), isNotNull);
      expect(validarCorreo('a@b'), isNotNull);
      expect(validarCorreo('a b@c.com'), isNotNull);
    });
  });

  group('validarContrasena', () {
    test('exige 8 caracteres con letras y numeros', () {
      expect(validarContrasena('abc123'), contains('8'));
      expect(validarContrasena('solamenteletras'), isNotNull);
      expect(validarContrasena('12345678'), isNotNull);
      expect(validarContrasena('playa2026'), isNull);
    });
    test('la confirmacion debe coincidir', () {
      expect(validarConfirmacion('playa2026', 'playa2026'), isNull);
      expect(validarConfirmacion('playa2025', 'playa2026'), isNotNull);
      expect(validarConfirmacion('', 'playa2026'), isNotNull);
    });
  });

  test('validarNombre limita el largo', () {
    expect(validarNombre('Ana'), isNull);
    expect(validarNombre(' '), isNotNull);
    expect(validarNombre('A'), isNotNull);
    expect(validarNombre('x' * 41), isNotNull);
  });

  test('validarCodigo acepta solo digitos', () {
    expect(validarCodigo('123456'), isNull);
    expect(validarCodigo('12345'), isNotNull);
    expect(validarCodigo('12a456'), isNotNull);
  });

  group('mensajeErrorCuenta', () {
    test('traduce codigos conocidos', () {
      expect(mensajeErrorCuenta(codigo: 'invalid_credentials'),
          'Correo o contraseña incorrectos.');
      expect(mensajeErrorCuenta(codigo: 'user_already_exists'),
          contains('Ya existe'));
      expect(mensajeErrorCuenta(codigo: 'otp_expired'), contains('código'));
      expect(mensajeErrorCuenta(codigo: 'over_email_send_rate_limit'),
          contains('Demasiados'));
    });
    test('usa el mensaje cuando no hay codigo', () {
      expect(mensajeErrorCuenta(mensaje: 'Invalid login credentials'),
          'Correo o contraseña incorrectos.');
      expect(
          mensajeErrorCuenta(
              mensaje: 'SocketException: Failed host lookup: x.supabase.co'),
          contains('Sin conexión'));
    });
    test('errores de servidor y desconocidos', () {
      expect(mensajeErrorCuenta(estadoHttp: 503), contains('servidor'));
      expect(mensajeErrorCuenta(mensaje: 'algo raro'),
          'No se pudo completar. Inténtalo de nuevo.');
    });
  });
}
