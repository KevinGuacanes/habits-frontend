import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../domain/entities/user.dart';
import '../providers/admin_provider.dart';
import '../providers/admin_settings_provider.dart';
import '../widgets/habit_personal_stats_card.dart';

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
    final adminSettings = context.watch<AdminSettingsProvider>();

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
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(context),
                            const SizedBox(height: 20),
                            if (adminSettings.showAdminHabits) ...[
                              _anim(0, const HabitPersonalStatsCard()),
                              const SizedBox(height: 24),
                            ],
                            _anim(1, _buildSummaryCards(admin)),
                            const SizedBox(height: 24),
                            _anim(2, _buildTop5(admin.top5Users)),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ),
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

  Widget _buildTop5(List<User> top5) {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.leaderboard_rounded, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Top 5 Usuarios',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (top5.isEmpty)
            Center(child: Text('Sin información suficiente', style: TextStyle(color: AppTheme.textSec(context)))),
          ...top5.asMap().entries.map((e) {
            final u = e.value;
            final isFirst = e.key == 0;
            final rankColor = isFirst ? AppTheme.warning : AppTheme.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rankColor.withAlpha(isFirst ? 30 : 15),
                      border: isFirst ? Border.all(color: rankColor.withAlpha(60)) : null,
                    ),
                    child: Text('${e.key + 1}', style: TextStyle(
                      fontWeight: FontWeight.w800, color: rankColor, fontSize: 13,
                    )),
                  ),
                  const SizedBox(width: 14),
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBgE(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.border(context)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bolt_rounded, size: 14, color: AppTheme.warning),
                        const SizedBox(width: 4),
                        Text(
                          '${u.totalHabits}',
                          style: TextStyle(
                            color: AppTheme.textPrimary(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
}

// ═══════════════════════════════════════════
//  WIDGETS AUXILIARES
// ═══════════════════════════════════════════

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
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(color: AppTheme.textSec(context), fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context)),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(fontSize: 11, color: AppTheme.textMut(context), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
