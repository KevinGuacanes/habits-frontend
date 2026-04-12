import 'package:flutter/material.dart';
import '../../core/services/token_service.dart';

class AdminSettingsProvider extends ChangeNotifier {
  bool _showAdminHabits = TokenService.showAdminHabits;

  bool get showAdminHabits => _showAdminHabits;

  Future<void> toggleAdminHabits() async {
    _showAdminHabits = !_showAdminHabits;
    await TokenService.setAdminHabits(_showAdminHabits);
    notifyListeners();
  }
}
