import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementación del repositorio de autenticación.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({String token, User user})> login({
    required String username,
    required String password,
  }) async {
    final result = await remoteDataSource.login(username, password);

    final token = result['token'] as String;
    final userData = result['user'] as Map<String, dynamic>;

    final user = User(
      id: userData['id'] as int? ?? 0,
      firstName: userData['firstName'] as String? ?? '',
      lastName: userData['lastName'] as String? ?? '',
      username: userData['username'] as String? ?? '',
      role: userData['role'] as String? ?? 'User',
    );

    return (token: token, user: user);
  }

  @override
  Future<String> register({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required int gender,
    required String username,
    required String password,
  }) {
    return remoteDataSource.register({
      'firstName': firstName,
      'lastName': lastName,
      'birthDate': birthDate.toIso8601String(),
      'gender': gender,
      'username': username,
      'password': password,
    });
  }
}
