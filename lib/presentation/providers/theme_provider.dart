import 'package:flutter/material.dart';
import '../../core/services/token_service.dart';

/// Provider de tema claro/oscuro persistente.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode;

  ThemeProvider() : _mode = TokenService.isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> toggle() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    await TokenService.setDarkMode(isDark);
    notifyListeners();
  }
}
