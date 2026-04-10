import 'package:flutter/material.dart';

import '../../core/services/token_service.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/register.dart';

/// Provider de autenticación con rol y estado.
class AuthProvider extends ChangeNotifier {
  final Login loginUseCase;
  final Register registerUseCase;

  AuthProvider({required this.loginUseCase, required this.registerUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool get isAuthenticated => TokenService.hasToken;
  bool get isAdmin => TokenService.isAdmin;
  String get displayName => TokenService.displayName;
  String get role => TokenService.role;

  Future<bool> login({required String username, required String password}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await loginUseCase(username: username, password: password);

      await TokenService.saveToken(result.token);
      await TokenService.saveUser(
        id: result.user.id,
        firstName: result.user.firstName,
        lastName: result.user.lastName,
        username: result.user.username,
        role: result.user.role,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> register({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required int gender,
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final message = await registerUseCase(
        firstName: firstName, lastName: lastName,
        birthDate: birthDate, gender: gender,
        username: username, password: password,
      );
      _isLoading = false;
      notifyListeners();
      return message;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> logout() async {
    await TokenService.clear();
    notifyListeners();
  }
}
