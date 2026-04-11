import 'package:flutter/material.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../../domain/entities/user.dart';

/// Provider del panel de administración.
class AdminProvider extends ChangeNotifier {
  final AdminRemoteDataSource dataSource;

  AdminProvider({required this.dataSource});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _error = '';
  String get error => _error;

  int _totalUsers = 0;
  int get totalUsers => _totalUsers;

  List<User> _allUsers = [];
  String _statusFilter = 'all'; // 'all', 'active', 'blocked'

  String get statusFilter => _statusFilter;

  List<User> get users {
    switch (_statusFilter) {
      case 'active':
        return _allUsers.where((u) => u.isActive).toList();
      case 'blocked':
        return _allUsers.where((u) => !u.isActive).toList();
      default:
        return _allUsers;
    }
  }

  List<User> get top5Users {
    final sorted = List<User>.from(_allUsers)
      ..sort((a, b) => b.totalHabits.compareTo(a.totalHabits));
    return sorted.take(5).toList();
  }

  int get totalHabits =>
      _allUsers.fold(0, (sum, u) => sum + u.totalHabits);

  int get activeUsers => _allUsers.where((u) => u.isActive).length;
  int get blockedUsers => _allUsers.where((u) => !u.isActive).length;

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final data = await dataSource.getDashboard();
      _totalUsers = data['totalUsers'] as int? ?? 0;

      final usersList = data['users'] as List<dynamic>? ?? [];
      _allUsers = usersList
          .map((u) => User.fromJson(u as Map<String, dynamic>))
          .toList();

      _isLoading = false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<String?> toggleUserStatus(int userId) async {
    try {
      final message = await dataSource.toggleUserStatus(userId);
      // Actualización local optimista (sin loading → sin parpadeo)
      final idx = _allUsers.indexWhere((u) => u.id == userId);
      if (idx != -1) {
        final u = _allUsers[idx];
        _allUsers[idx] = User(
          id: u.id,
          username: u.username,
          firstName: u.firstName,
          lastName: u.lastName,
          role: u.role,
          isActive: !u.isActive,
          totalHabits: u.totalHabits,
        );
        notifyListeners();
      }
      return message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> changeUserPassword(int userId, String newPassword) async {
    try {
      return await dataSource.changeUserPassword(userId, newPassword);
    } catch (e) {
      return e.toString();
    }
  }
}
