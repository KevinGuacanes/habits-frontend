import 'package:flutter/material.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../domain/entities/user.dart';
import '../../core/services/token_service.dart';

/// Provider del perfil de usuario.
class ProfileProvider extends ChangeNotifier {
  final ProfileRemoteDataSource dataSource;

  ProfileProvider({required this.dataSource});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _error = '';
  String get error => _error;

  User? _profile;
  User? get profile => _profile;

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final data = await dataSource.getProfile();
      _profile = User.fromJson(data);

      // Actualizar nombre local
      await TokenService.saveUser(
        id: TokenService.userId,
        firstName: _profile!.firstName,
        lastName: _profile!.lastName,
        username: _profile!.username,
        role: _profile!.role,
      );

      _isLoading = false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<String?> updateProfile({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required int gender,
  }) async {
    try {
      final message = await dataSource.updateProfile({
        'firstName': firstName,
        'lastName': lastName,
        'birthDate': birthDate.toIso8601String(),
        'gender': gender,
      });
      await loadProfile();
      return message;
    } catch (e) {
      return null;
    }
  }

  Future<String?> changePassword(String currentPassword, String newPassword) async {
    try {
      return await dataSource.changePassword(currentPassword, newPassword);
    } catch (e) {
      return null;
    }
  }
}
