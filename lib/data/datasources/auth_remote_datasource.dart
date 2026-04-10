import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';

/// Datasource remoto para autenticación.
class AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSource({http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// POST /api/Auth/login → { token, user: { id, firstName, lastName, username, role } }
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await client.post(
      Uri.parse(ApiConstants.loginUrl),
      headers: _headers,
      body: jsonEncode({'username': username, 'password': password}),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) return json;
    throw ServerException(
      json['message'] as String? ?? 'Error al iniciar sesión',
      statusCode: response.statusCode,
    );
  }

  /// POST /api/Auth/register → { message, role }
  Future<String> register(Map<String, dynamic> userData) async {
    final response = await client.post(
      Uri.parse(ApiConstants.registerUrl),
      headers: _headers,
      body: jsonEncode(userData),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Registrado correctamente';
    }
    throw ServerException(
      json['message'] as String? ?? 'Error al registrar',
      statusCode: response.statusCode,
    );
  }
}
