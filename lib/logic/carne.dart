/// Datos del carne del Pasaporte Esmeraldeno (Dart puro).
library;

import 'dart:math';

const _hex = '0123456789ABCDEF';

/// Numero de pasaporte local, tipo ESM-4F2A91. Se usa mientras el usuario
/// no tiene cuenta; con cuenta se usa el numero del perfil en la nube.
String generarNumeroPasaporte([Random? azar]) {
  final r = azar ?? Random.secure();
  final codigo = List.generate(6, (_) => _hex[r.nextInt(16)]).join();
  return 'ESM-$codigo';
}

final _formato = RegExp(r'^ESM-[0-9A-F]{6}$');
bool numeroPasaporteValido(String? numero) =>
    numero != null && _formato.hasMatch(numero);

/// Texto del codigo QR del carne. Solo lleva datos publicos del pasaporte:
/// ni correo, ni fotos, ni ubicaciones.
String textoQrCarne({
  required String numero,
  required String nombre,
  required int sellos,
  required int totalLugares,
  required String nivel,
}) {
  final titular = nombre.trim().isEmpty ? 'Viajero' : nombre.trim();
  return [
    'Esmeraldas Explorer',
    'Pasaporte $numero',
    'Titular: $titular',
    'Nivel: $nivel',
    'Sellos: $sellos de $totalLugares',
  ].join('\n');
}
