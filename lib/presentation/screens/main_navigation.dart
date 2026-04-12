import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../core/services/token_service.dart';
import '../providers/admin_settings_provider.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'admin_dashboard_screen.dart';
import 'user_dashboard_screen.dart';
import 'admin_users_screen.dart';

/// Barra de navegación inferior que cambia tabs según rol y ajustes.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = TokenService.isAdmin;
    final adminSettings = context.watch<AdminSettingsProvider>();
    final showHabits = !isAdmin || adminSettings.showAdminHabits;

    final List<Widget> pages = [];
    final List<BottomNavigationBarItem> items = [];

    if (isAdmin) {
      pages.add(const AdminDashboardScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'));
      
      pages.add(const AdminUsersScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Usuarios'));

      if (showHabits) {
        pages.add(const HomeScreen());
        items.add(const BottomNavigationBarItem(icon: Icon(Icons.bolt_rounded), label: 'Hábitos'));
      }

      pages.add(const ProfileScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'));
    } else {
      pages.add(const UserDashboardScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'));

      pages.add(const HomeScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.bolt_rounded), label: 'Hábitos'));

      pages.add(const ProfileScreen());
      items.add(const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'));
    }

    // Asegurar que el índice no esté fuera de rango después de un cambio de pestañas
    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.border(context), width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: items,
        ),
      ),
    );
  }
}
