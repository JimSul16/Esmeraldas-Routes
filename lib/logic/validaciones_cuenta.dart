/// Validaciones y mensajes de la cuenta (Dart puro, sin Flutter).
library;

final _correo = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

/// Minimo de caracteres de la contrasena.
const minimoContrasena = 8;

/// Devuelve el mensaje de error o null si el valor es valido.
String? validarNombre(String? valor) {
  final v = valor?.trim() ?? '';
  if (v.isEmpty) return 'Escribe tu nombre.';
  if (v.length < 2) return 'El nombre es muy corto.';
  if (v.length > 40) return 'Máximo 40 caracteres.';
  return null;
}

String? validarCorreo(String? valor) {
  final v = valor?.trim() ?? '';
  if (v.isEmpty) return 'Escribe tu correo.';
  if (!_correo.hasMatch(v)) return 'Ese correo no parece válido.';
  return null;
}

String? validarContrasena(String? valor) {
  final v = valor ?? '';
  if (v.isEmpty) return 'Escribe una contraseña.';
  if (v.length < minimoContrasena) {
    return 'Usa al menos $minimoContrasena caracteres.';
  }
  if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
    return 'Combina letras y números.';
  }
  return null;
}

String? validarConfirmacion(String? valor, String original) {
  if ((valor ?? '').isEmpty) return 'Repite la contraseña.';
  if (valor != original) return 'Las contraseñas no coinciden.';
  return null;
}

/// Codigo enviado por correo (Supabase usa 6 digitos por defecto).
String? validarCodigo(String? valor) {
  final v = valor?.trim() ?? '';
  if (!RegExp(r'^\d{6,10}$').hasMatch(v)) {
    return 'Escribe el código de 6 dígitos del correo.';
  }
  return null;
}

/// Traduce un error del servidor de autenticacion a un mensaje en espanol.
/// [codigo] es el codigo de error de Supabase Auth (puede ser null) y
/// [mensaje] el texto original en ingles.
String mensajeErrorCuenta({String? codigo, String? mensaje, int? estadoHttp}) {
  final m = (mensaje ?? '').toLowerCase();
  switch (codigo) {
    case 'invalid_credentials':
      return 'Correo o contraseña incorrectos.';
    case 'email_not_confirmed':
      return 'Confirma tu correo con el código que te enviamos.';
    case 'user_already_exists':
    case 'email_exists':
      return 'Ya existe una cuenta con ese correo. Inicia sesión.';
    case 'weak_password':
      return 'La contraseña es muy débil. Usa al menos '
          '$minimoContrasena caracteres con letras y números.';
    case 'same_password':
      return 'La nueva contraseña debe ser distinta a la anterior.';
    case 'otp_expired':
      return 'El código venció o no es correcto. Pide uno nuevo.';
    case 'over_email_send_rate_limit':
    case 'over_request_rate_limit':
      return 'Demasiados intentos. Espera unos minutos y vuelve a probar.';
    case 'signup_disabled':
    case 'email_provider_disabled':
      return 'El registro está desactivado por ahora.';
    case 'user_banned':
      return 'Esta cuenta está suspendida.';
    case 'validation_failed':
      return 'Revisa los datos e inténtalo de nuevo.';
  }
  if (m.contains('invalid login credentials')) {
    return 'Correo o contraseña incorrectos.';
  }
  if (m.contains('email not confirmed')) {
    return 'Confirma tu correo con el código que te enviamos.';
  }
  if (m.contains('socket') ||
      m.contains('failed host lookup') ||
      m.contains('network') ||
      m.contains('timed out')) {
    return 'Sin conexión. Revisa tu internet e inténtalo de nuevo.';
  }
  if (estadoHttp != null && estadoHttp >= 500) {
    return 'El servidor no responde. Inténtalo más tarde.';
  }
  return 'No se pudo completar. Inténtalo de nuevo.';
}
