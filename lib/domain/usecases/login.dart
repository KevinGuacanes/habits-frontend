import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Caso de uso para iniciar sesión.
class Login {
  final AuthRepository repository;
  Login(this.repository);

  Future<({String token, User user})> call({
    required String username,
    required String password,
  }) {
    return repository.login(username: username, password: password);
  }
}
