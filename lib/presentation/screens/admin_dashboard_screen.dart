import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../domain/entities/user.dart';
import '../providers/admin_provider.dart';
import '../providers/theme_provider.dart';

/// Pantalla de dashboard de administrador con top 3, lista y filtros.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadDashboard();
      _animCtrl.forward();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Widget _anim(int i, Widget child) {
    final s = (i * 0.1).clamp(0.0, 0.6);
    final e = (s + 0.4).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<AdminProvider>(
          builder: (_, admin, _) {
            if (admin.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              onRefresh: () async {
                await admin.loadDashboard();
                _animCtrl.reset();
                _animCtrl.forward();
              },
              color: AppTheme.primary,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),
                  _anim(0, _buildSummaryCards(admin)),
                  const SizedBox(height: 24),
                  _anim(1, _buildTop3(admin.top3Users)),
                  const SizedBox(height: 24),
                  _anim(2, _buildFilterChips(admin)),
                  const SizedBox(height: 12),
                  ...admin.users.asMap().entries.map(
                    (e) => _anim(3 + e.key, _buildUserTile(context, admin, e.value)),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary(context),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Panel de Administración',
                style: TextStyle(color: AppTheme.textSec(context), fontSize: 13),
              ),
            ],
          ),
        ),
        _ThemeToggle(),
      ],
    );
  }

  Widget _buildSummaryCards(AdminProvider admin) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.people_rounded,
            label: 'Usuarios',
            value: '${admin.totalUsers}',
            gradient: AppTheme.primaryGradient,
            sub: '${admin.activeUsers} activos',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.auto_graph_rounded,
            label: 'Hábitos',
            value: '${admin.totalHabits}',
            gradient: AppTheme.accentGradient,
            sub: '${admin.blockedUsers} bloqueados',
          ),
        ),
      ],
    );
  }

  Widget _buildTop3(List<User> top3) {
    final medals = ['🥇', '🥈', '🥉'];
    final gradients = [AppTheme.goldGradient, AppTheme.primaryGradient, AppTheme.accentGradient];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Top 3 Usuarios',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (top3.isEmpty)
            Text('Sin datos', style: TextStyle(color: AppTheme.textSec(context))),
          ...top3.asMap().entries.map((e) {
            final u = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Text(medals[e.key], style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        Text(
                          '@${u.username} · ${u.role}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSec(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradients[e.key]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${u.totalHabits} hábitos',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChips(AdminProvider admin) {
    return Row(
      children: [
        Text('Usuarios', style: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary(context),
        )),
        const Spacer(),
        _MiniChip(
          label: 'Todos',
          isSelected: admin.statusFilter == 'all',
          onTap: () => admin.setStatusFilter('all'),
        ),
        const SizedBox(width: 6),
        _MiniChip(
          label: 'Activos',
          isSelected: admin.statusFilter == 'active',
          color: AppTheme.success,
          onTap: () => admin.setStatusFilter('active'),
        ),
        const SizedBox(width: 6),
        _MiniChip(
          label: 'Bloqueados',
          isSelected: admin.statusFilter == 'blocked',
          color: AppTheme.error,
          onTap: () => admin.setStatusFilter('blocked'),
        ),
      ],
    );
  }

  Widget _buildUserTile(BuildContext context, AdminProvider admin, User user) {
    return Dismissible(
      key: ValueKey('user_${user.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final msg = await admin.toggleUserStatus(user.id);
        if (mounted && msg != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppTheme.primary),
          );
        }
        return false; // Don't remove the item
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: user.isActive ? AppTheme.error.withAlpha(40) : AppTheme.success.withAlpha(40),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(
          user.isActive ? Icons.block_rounded : Icons.check_circle_rounded,
          color: user.isActive ? AppTheme.error : AppTheme.success,
          size: 28,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: user.isActive
                ? AppTheme.border(context)
                : AppTheme.error.withAlpha(40),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: (user.isAdminRole ? AppTheme.warning : AppTheme.primary).withAlpha(30),
              child: Text(
                user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '?',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: user.isAdminRole ? AppTheme.warning : AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  Text(
                    '@${user.username} · ${user.role} · ${user.totalHabits} hábitos',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSec(context)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (user.isActive ? AppTheme.success : AppTheme.error).withAlpha(20),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                user.isActive ? 'Activo' : 'Bloqueado',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: user.isActive ? AppTheme.success : AppTheme.error,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_left_rounded, color: AppTheme.textMut(context), size: 18),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
//  WIDGETS AUXILIARES
// ═══════════════════════════════════════════

class _ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return GestureDetector(
      onTap: () => theme.toggle(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Icon(
          theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          color: theme.isDark ? AppTheme.warning : AppTheme.primaryLight,
          size: 22,
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<Color> gradient;
  final String sub;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.gradient,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gradient[0].withAlpha(20), gradient[1].withAlpha(10)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gradient[0].withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gradient[0], size: 28),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary(context),
              )),
          Text(label,
              style: TextStyle(color: AppTheme.textSec(context), fontSize: 13)),
          const SizedBox(height: 4),
          Text(sub,
              style: TextStyle(color: AppTheme.textMut(context), fontSize: 11)),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _MiniChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? c.withAlpha(25) : AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? c.withAlpha(80) : AppTheme.border(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? c : AppTheme.textSec(context),
          ),
        ),
      ),
    );
  }
}
