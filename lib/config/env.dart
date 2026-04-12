import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Clase para acceder a variables de entorno de forma centralizada.
class Env {
  /// URL base del backend API, leída desde el archivo .env
  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';

  /// URL de frases positivas
  static String get quoteApiUrl =>
      dotenv.env['QUOTE_API_URL'] ?? 'https://www.positive-api.online/phrase/esp';
}
