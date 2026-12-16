import 'dart:math';

import 'package:esmeraldas_explorer/logic/carne.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el numero generado tiene el formato ESM-XXXXXX', () {
    for (var i = 0; i < 50; i++) {
      expect(numeroPasaporteValido(generarNumeroPasaporte()), isTrue);
    }
  });

  test('con la misma semilla se obtiene el mismo numero', () {
    expect(generarNumeroPasaporte(Random(7)), generarNumeroPasaporte(Random(7)));
  });

  test('numeroPasaporteValido rechaza formatos incorrectos', () {
    expect(numeroPasaporteValido(null), isFalse);
    expect(numeroPasaporteValido('ESM-12345'), isFalse);
    expect(numeroPasaporteValido('esm-abcdef'), isFalse);
    expect(numeroPasaporteValido('ESM-ABCDEG'), isFalse);
    expect(numeroPasaporteValido('ESM-0A1B2C'), isTrue);
  });

  test('el QR lleva solo datos publicos del pasaporte', () {
    final qr = textoQrCarne(
      numero: 'ESM-0A1B2C',
      nombre: '  Ana ',
      sellos: 5,
      totalLugares: 14,
      nivel: 'Explorador',
    );
    expect(qr, contains('Pasaporte ESM-0A1B2C'));
    expect(qr, contains('Titular: Ana'));
    expect(qr, contains('Sellos: 5 de 14'));
    expect(qr, isNot(contains('@')));
  });

  test('sin nombre el titular es Viajero', () {
    final qr = textoQrCarne(
        numero: 'ESM-0A1B2C',
        nombre: ' ',
        sellos: 0,
        totalLugares: 14,
        nivel: 'Visitante');
    expect(qr, contains('Titular: Viajero'));
  });
}
