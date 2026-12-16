/// Configuracion de Supabase.
///
/// Los valores llegan al compilar con --dart-define, para no guardar
/// claves en el repositorio:
///
/// ```
/// flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co
///             --dart-define=SUPABASE_KEY=CLAVE_PUBLICA
/// ```
///
/// Solo va la clave publica (publishable/anon). La clave service_role
/// nunca debe ir en la app.
class NubeConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const clavePublica = String.fromEnvironment('SUPABASE_KEY');

  /// Sin configuracion la app funciona igual, solo sin cuenta ni nube.
  static bool get configurada => url.isNotEmpty && clavePublica.isNotEmpty;

  /// Bucket privado de fotos de visitas.
  static const bucketFotos = 'fotos-visitas';
}
