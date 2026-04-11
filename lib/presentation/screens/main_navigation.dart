import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../core/services/token_service.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_users_screen.dart';

/// Barra de navegación inferior que cambia tabs según rol.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  late final bool _isAdmin;
  late final List<Widget> _pages;
  late final List<BottomNavigationBarItem> _items;

  @override
  void initState() {
    super.initState();
    _isAdmin = TokenService.isAdmin;

    if (_isAdmin) {
      _pages = const [
        AdminDashboardScreen(),
        AdminUsersScreen(),
        HomeScreen(),
        ProfileScreen(),
      ];
      _items = const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Usuarios'),
        BottomNavigationBarItem(icon: Icon(Icons.bolt_rounded), label: 'Hábitos'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'),
      ];
    } else {
      _currentIndex = 0;
      _pages = const [
        HomeScreen(),
        ProfileScreen(),
      ];
      _items = const [
        BottomNavigationBarItem(icon: Icon(Icons.bolt_rounded), label: 'Hábitos'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _pages[_currentIndex],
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
          items: _items,
        ),
      ),
    );
  }
}
