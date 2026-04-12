import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de almacenamiento del token JWT, usuario y rol.
class TokenService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ─── Token ───
  static String? get token => _prefs?.getString('jwt_token');
  static bool get hasToken => token != null && token!.isNotEmpty;

  static Future<void> saveToken(String token) async {
    await _prefs?.setString('jwt_token', token);
  }

  // ─── Datos de usuario ───
  static int get userId => _prefs?.getInt('user_id') ?? 0;
  static String? get firstName => _prefs?.getString('user_first_name');
  static String? get lastName => _prefs?.getString('user_last_name');
  static String? get username => _prefs?.getString('user_username');
  static String get role => _prefs?.getString('user_role') ?? 'User';
  static bool get isAdmin => role == 'Admin';

  static String get displayName {
    final fn = firstName ?? '';
    final ln = lastName ?? '';
    if (fn.isEmpty && ln.isEmpty) return username ?? 'Usuario';
    return '$fn $ln'.trim();
  }

  static Future<void> saveUser({
    required int id,
    required String firstName,
    required String lastName,
    required String username,
    required String role,
  }) async {
    await _prefs?.setInt('user_id', id);
    await _prefs?.setString('user_first_name', firstName);
    await _prefs?.setString('user_last_name', lastName);
    await _prefs?.setString('user_username', username);
    await _prefs?.setString('user_role', role);
  }

  // ─── Tema ───
  static bool get isDarkMode => _prefs?.getBool('is_dark_mode') ?? true;
  static Future<void> setDarkMode(bool value) async {
    await _prefs?.setBool('is_dark_mode', value);
  }

  // ─── Paginación ───
  static int get pageSize => _prefs?.getInt('page_size') ?? 10;
  static Future<void> setPageSize(int value) async {
    await _prefs?.setInt('page_size', value);
  }

  // ─── Admin Settings ───
  static bool get showAdminHabits => _prefs?.getBool('show_admin_habits') ?? false;
  static Future<void> setAdminHabits(bool value) async {
    await _prefs?.setBool('show_admin_habits', value);
  }

  /// Cierra sesión.
  static Future<void> clear() async {
    final isDark = isDarkMode;
    final ps = pageSize;
    final sah = showAdminHabits;
    await _prefs?.clear();
    await setDarkMode(isDark);
    await setPageSize(ps);
    await setAdminHabits(sah);
  }
}
