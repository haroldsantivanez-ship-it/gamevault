/// Dirección de la API.
///
/// - Cuando la API está en Render, pon aquí la URL que te da Render.
/// - Si la corres en tu PC (npm run dev) y usas el emulador de Android,
///   usa 'http://10.0.2.2:3000' (10.0.2.2 es "tu PC" vista desde el emulador).
class ApiConfig {
  static const String baseUrl = 'https://gamevault-api-f8k5.onrender.com';

  static const String juegos = '$baseUrl/api/juegos';
  static const String health = '$baseUrl/api/health';

  /// Render (plan gratis) "duerme" la API si no se usa por un rato
  /// y la primera petición puede tardar hasta ~50 segundos en despertarla.
  static const Duration timeout = Duration(seconds: 60);
}
