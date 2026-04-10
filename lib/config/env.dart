import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Clase para acceder a variables de entorno de forma centralizada.
class Env {
  /// URL base del backend API, leída desde el archivo .env
  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
}
