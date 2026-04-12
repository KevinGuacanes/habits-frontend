import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/token_service.dart';
import '../models/habit_model.dart';
import '../models/stats_model.dart';
import '../models/paged_response_model.dart';

/// Datasource remoto que ejecuta las llamadas HTTP al backend.
class HabitRemoteDataSource {
  final http.Client client;

  HabitRemoteDataSource({http.Client? client})
      : client = client ?? http.Client();

  /// Headers comunes con JWT Bearer token.
  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = TokenService.token;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// GET /api/Habits — Lista paginada de hábitos.
  Future<PagedResponseModel<HabitModel>> getHabits({
    int pageNumber = 1,
    int pageSize = 10,
    String sortOrder = 'desc',
    bool? isActive = true,
  }) async {
    final queryParams = <String, String>{
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
      'sortOrder': sortOrder,
    };
    if (isActive != null) {
      queryParams['isActive'] = isActive.toString();
    }

    final uri = Uri.parse(ApiConstants.habitsUrl)
        .replace(queryParameters: queryParams);

    final response = await client.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PagedResponseModel.fromJson(
          json, (item) => HabitModel.fromJson(item));
    } else {
      throw ServerException(
        'Error al obtener hábitos',
        statusCode: response.statusCode,
      );
    }
  }

  /// POST /api/Habits — Crear un nuevo hábito.
  Future<HabitModel> createHabit(Map<String, dynamic> habitData) async {
    final response = await client.post(
      Uri.parse(ApiConstants.habitsUrl),
      headers: _headers,
      body: jsonEncode(habitData),
    );

    if (response.statusCode == 201) {
      return HabitModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw ServerException(
        'Error al crear hábito',
        statusCode: response.statusCode,
      );
    }
  }

  /// PUT /api/Habits/{id} — Actualizar hábito.
  Future<HabitModel> updateHabit(int id, Map<String, dynamic> data) async {
    final response = await client.put(
      Uri.parse(ApiConstants.habitUpdateUrl(id)),
      headers: _headers,
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return HabitModel.fromJson(json['habit'] as Map<String, dynamic>);
    } else {
      throw ServerException(
        'Error al actualizar hábito',
        statusCode: response.statusCode,
      );
    }
  }

  /// DELETE /api/Habits/{id} — Borrado lógico.
  Future<void> deleteHabit(int id) async {
    final response = await client.delete(
      Uri.parse(ApiConstants.habitDeleteUrl(id)),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw ServerException(
        'Error al eliminar hábito',
        statusCode: response.statusCode,
      );
    }
  }

  /// POST /api/Habits/{id}/check — Marcar cumplimiento.
  Future<String> checkHabit(int id, DateTime date) async {
    final response = await client.post(
      Uri.parse(ApiConstants.habitCheckUrl(id)),
      headers: _headers,
      body: jsonEncode({'date': date.toIso8601String()}),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return json['message'] as String? ?? '¡Hábito marcado como cumplido!';
    } else if (response.statusCode == 409) {
      throw ConflictException(
          json['message'] as String? ?? 'Ya registraste este hábito hoy.');
    } else if (response.statusCode == 400) {
      throw ServerException(
        json['message'] as String? ?? 'Solicitud inválida.',
        statusCode: 400,
      );
    } else {
      throw ServerException(
        'Error al marcar hábito',
        statusCode: response.statusCode,
      );
    }
  }

  /// GET /api/Habits/{id}/stats — Estadísticas.
  Future<StatsModel> getHabitStats(int id) async {
    final response = await client.get(
      Uri.parse(ApiConstants.habitStatsUrl(id)),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return StatsModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw ServerException(
        'Error al obtener estadísticas',
        statusCode: response.statusCode,
      );
    }
  }

  /// GET /api/Habits/{id}/history — Historial finalizado.
  Future<List<DateTime>> getHabitHistory(int id) async {
    final response = await client.get(
      Uri.parse(ApiConstants.habitHistoryUrl(id)),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((e) => DateTime.parse(e as String)).toList();
    } else {
      throw ServerException(
        'Error al obtener historial',
        statusCode: response.statusCode,
      );
    }
  }

  /// POST /api/Habits/{id}/bulk-check — Cumplimiento masivo histórico.
  Future<String> bulkCheckHabit(int id, List<DateTime> dates) async {
    final body = {
      'dates': dates.map((d) => d.toIso8601String()).toList(),
    };
    final response = await client.post(
      Uri.parse(ApiConstants.habitBulkCheckUrl(id)),
      headers: _headers,
      body: jsonEncode(body),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return json['message'] as String? ?? 'Historial guardado exitosamente.';
    } else {
      throw ServerException(
        json['message'] as String? ?? 'Error al guardar historial masivo',
        statusCode: response.statusCode,
      );
    }
  }
}
