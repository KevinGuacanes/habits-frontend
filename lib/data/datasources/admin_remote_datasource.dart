import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/token_service.dart';

/// Datasource remoto para operaciones de administrador.
class AdminRemoteDataSource {
  final http.Client client;

  AdminRemoteDataSource({http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (TokenService.token != null) 'Authorization': 'Bearer ${TokenService.token}',
      };

  /// GET /api/Admin/dashboard
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await client.get(
      Uri.parse(ApiConstants.adminDashboardUrl),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ServerException('Error al cargar dashboard', statusCode: response.statusCode);
  }

  /// PUT /api/Admin/toggle-status/{userId}
  Future<String> toggleUserStatus(int userId) async {
    final response = await client.put(
      Uri.parse(ApiConstants.adminToggleStatusUrl(userId)),
      headers: _headers,
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Estado actualizado';
    }
    throw ServerException(
      json['message'] as String? ?? 'Error al cambiar estado',
      statusCode: response.statusCode,
    );
  }

  /// PUT /api/Admin/change-password/{userId}
  Future<String> changeUserPassword(int userId, String newPassword) async {
    final response = await client.put(
      Uri.parse(ApiConstants.adminChangePasswordUrl(userId)),
      headers: _headers,
      body: jsonEncode({'newPassword': newPassword}),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Contraseña actualizada';
    }
    throw ServerException(
      json['message'] as String? ?? 'Error al cambiar contraseña',
      statusCode: response.statusCode,
    );
  }
}
