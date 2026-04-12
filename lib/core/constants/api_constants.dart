import '../../config/env.dart';

/// Constantes de endpoints del API backend.
class ApiConstants {
  static String get baseUrl => Env.apiBaseUrl;

  // ─── Auth ───
  static String get loginUrl => '$baseUrl/api/Auth/login';
  static String get registerUrl => '$baseUrl/api/Auth/register';
  static String get seedAdminUrl => '$baseUrl/api/Auth/seed-admin';

  // ─── Habits ───
  static String get habitsUrl => '$baseUrl/api/Habits';
  static String habitUpdateUrl(int id) => '$baseUrl/api/Habits/$id';
  static String habitCheckUrl(int id) => '$baseUrl/api/Habits/$id/check';
  static String habitStatsUrl(int id) => '$baseUrl/api/Habits/$id/stats';
  static String habitDeleteUrl(int id) => '$baseUrl/api/Habits/$id';
  static String habitHistoryUrl(int id) => '$baseUrl/api/Habits/$id/history';
  static String habitBulkCheckUrl(int id) => '$baseUrl/api/Habits/$id/bulk-check';

  // ─── Admin ───
  static String get adminDashboardUrl => '$baseUrl/api/Admin/dashboard';
  static String adminToggleStatusUrl(int userId) =>
      '$baseUrl/api/Admin/toggle-status/$userId';
  static String adminChangePasswordUrl(int userId) =>
      '$baseUrl/api/Admin/change-password/$userId';

  // ─── Profile ───
  static String get profileUrl => '$baseUrl/api/Profile';
  static String get profileUpdateInfoUrl => '$baseUrl/api/Profile/update-info';
  static String get profileChangePasswordUrl =>
      '$baseUrl/api/Profile/change-password';

  // ─── External ───
  static String get positiveQuoteUrl => Env.quoteApiUrl;
}
