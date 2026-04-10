import '../repositories/auth_repository.dart';

/// Caso de uso para registrar un nuevo usuario.
class Register {
  final AuthRepository repository;
  Register(this.repository);

  Future<String> call({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required int gender,
    required String username,
    required String password,
  }) {
    return repository.register(
      firstName: firstName,
      lastName: lastName,
      birthDate: birthDate,
      gender: gender,
      username: username,
      password: password,
    );
  }
}
