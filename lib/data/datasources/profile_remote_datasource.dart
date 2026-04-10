import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/token_service.dart';

/// Datasource remoto para operaciones de perfil de usuario.
class ProfileRemoteDataSource {
  final http.Client client;

  ProfileRemoteDataSource({http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (TokenService.token != null) 'Authorization': 'Bearer ${TokenService.token}',
      };

  /// GET /api/Profile
  Future<Map<String, dynamic>> getProfile() async {
    final response = await client.get(
      Uri.parse(ApiConstants.profileUrl),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ServerException('Error al cargar perfil', statusCode: response.statusCode);
  }

  /// PUT /api/Profile/update-info
  Future<String> updateProfile(Map<String, dynamic> data) async {
    final response = await client.put(
      Uri.parse(ApiConstants.profileUpdateInfoUrl),
      headers: _headers,
      body: jsonEncode(data),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Perfil actualizado';
    }
    throw ServerException(
      json['message'] as String? ?? 'Error al actualizar perfil',
      statusCode: response.statusCode,
    );
  }

  /// PUT /api/Profile/change-password
  Future<String> changePassword(String currentPassword, String newPassword) async {
    final response = await client.put(
      Uri.parse(ApiConstants.profileChangePasswordUrl),
      headers: _headers,
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Contraseña cambiada';
    }
    throw ServerException(
      json['message'] as String? ?? 'Error al cambiar contraseña',
      statusCode: response.statusCode,
    );
  }
}
