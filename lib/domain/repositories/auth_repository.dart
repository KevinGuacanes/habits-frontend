import '../entities/user.dart';

/// Contrato del repositorio de autenticación.
abstract class AuthRepository {
  /// Inicia sesión y retorna el token JWT + datos de usuario.
  Future<({String token, User user})> login({
    required String username,
    required String password,
  });

  /// Registra un nuevo usuario.
  Future<String> register({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required int gender,
    required String username,
    required String password,
  });
}
