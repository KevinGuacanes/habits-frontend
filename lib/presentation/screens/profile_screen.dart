import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/services/token_service.dart';

import '../../config/theme.dart';
import '../providers/profile_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/admin_settings_provider.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';
import 'package:fl_chart/fl_chart.dart';

/// Pantalla de perfil con edición, edad, cambio de contraseña y logout.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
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
      context.read<ProfileProvider>().loadProfile();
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
        child: Consumer<ProfileProvider>(
          builder: (_, prof, _) {
            if (prof.isLoading && prof.profile == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final p = prof.profile;
            if (p == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Error al cargar perfil', style: TextStyle(color: AppTheme.textSec(context))),
                    const SizedBox(height: 10),
                    ElevatedButton(onPressed: () => prof.loadProfile(), child: const Text('Reintentar')),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await prof.loadProfile();
                _animCtrl.reset();
                _animCtrl.forward();
              },
              color: AppTheme.primary,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _anim(0, _buildProfileCard(context, p)),
                  const SizedBox(height: 16),
                  _anim(1, _buildInfoCard(context, p)),
                  const SizedBox(height: 16),
                  _anim(2, _buildPasswordSection(context, prof)),
                  const SizedBox(height: 16),
                  _anim(3, _buildSettingsSection(context)),
                  const SizedBox(height: 24),
                  _anim(4, _buildLogoutButton(context)),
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
          child: Text(
            'Mi Perfil',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary(context),
              letterSpacing: -0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, p) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary.withAlpha(15),
            AppTheme.accent.withAlpha(8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withAlpha(30)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppTheme.primary.withAlpha(30),
            child: Text(
              p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            p.displayName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${p.username} · ${p.age} años',
            style: TextStyle(color: AppTheme.textSec(context), fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Badge(label: p.role, color: p.isAdminRole ? AppTheme.warning : AppTheme.primary),
              const SizedBox(width: 8),
              _Badge(label: p.genderLabel, color: AppTheme.accent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, p) {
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
              Icon(Icons.person_rounded, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Información Personal',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary(context),
                  )),
              const Spacer(),
              GestureDetector(
                onTap: () => _showEditDialog(context, p),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_rounded, size: 14, color: AppTheme.primary),
                      SizedBox(width: 4),
                      Text('Editar',
                          style: TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.badge_rounded, label: 'Nombre', value: p.firstName),
          _InfoRow(icon: Icons.badge_rounded, label: 'Apellido', value: p.lastName),
          _InfoRow(
            icon: Icons.cake_rounded,
            label: 'Nacimiento',
            value: p.birthDate != null ? DateFormat('dd/MM/yyyy').format(p.birthDate!) : 'N/A',
          ),
          _InfoRow(icon: Icons.calendar_today_rounded, label: 'Edad', value: '${p.age} años'),
          _InfoRow(icon: Icons.wc_rounded, label: 'Género', value: p.genderLabel),
        ],
      ),
    );
  }

  Widget _buildPasswordSection(BuildContext context, ProfileProvider prof) {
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
              const Icon(Icons.lock_rounded, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Seguridad',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showChangePasswordDialog(context, prof),
              icon: const Icon(Icons.key_rounded, size: 18),
              label: const Text('Cambiar Contraseña'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: BorderSide(color: AppTheme.border(context)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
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
              const Icon(Icons.settings_rounded, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Ajustes',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () => theme.toggle(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.cardBgE(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border(context)),
              ),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, anim) => RotationTransition(
                      turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: Icon(
                      theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      key: ValueKey(theme.isDark),
                      color: theme.isDark ? AppTheme.warning : AppTheme.primaryLight,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          theme.isDark ? 'Modo Oscuro' : 'Modo Claro',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        Text(
                          theme.isDark ? 'Toca para cambiar a modo claro' : 'Toca para cambiar a modo oscuro',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textMut(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 50,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: theme.isDark
                          ? const LinearGradient(colors: [Color(0xFF5C6BC0), Color(0xFF3949AB)])
                          : const LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFF9800)]),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: theme.isDark ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          theme.isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                          size: 14,
                          color: theme.isDark ? const Color(0xFF3949AB) : const Color(0xFFFF9800),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // ─── Habilitar Hábitos (Admin only) ───
          if (TokenService.isAdmin) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cardBgE(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border(context)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: AppTheme.primary, size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Habilitar hábitos',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context)),
                        ),
                        Text(
                          'Gestionar tus propios hábitos',
                          style: TextStyle(fontSize: 11, color: AppTheme.textMut(context)),
                        ),
                      ],
                    ),
                  ),
                  Consumer<AdminSettingsProvider>(
                    builder: (_, settings, __) => Switch(
                      value: settings.showAdminHabits,
                      onChanged: (_) => settings.toggleAdminHabits(),
                      activeColor: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          // ─── Paginación ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.cardBgE(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border(context)),
            ),
            child: Row(
              children: [
                const Icon(Icons.format_list_numbered_rounded, color: AppTheme.primary, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paginación',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context)),
                      ),
                      Text(
                        'Elementos por página',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMut(context)),
                      ),
                    ],
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: TokenService.pageSize,
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textSec(context)),
                    items: [5, 10, 20, 30, 100].map((e) {
                      return DropdownMenuItem(value: e, child: Text('$e', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary(context))));
                    }).toList(),
                    onChanged: (val) async {
                      if (val != null) {
                        await TokenService.setPageSize(val);
                        if (context.mounted) {
                          context.read<HabitProvider>().loadHabits(page: 1);
                          setState(() {});
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => _confirmLogout(context),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text('Cerrar Sesión', style: TextStyle(fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.error.withAlpha(20),
          foregroundColor: AppTheme.error,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  // ─── Diálogos ───

  void _showEditDialog(BuildContext context, p) {
    final fnCtrl = TextEditingController(text: p.firstName);
    final lnCtrl = TextEditingController(text: p.lastName);
    DateTime bd = p.birthDate ?? DateTime(2000);
    int gender = p.gender;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Editar Perfil'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: fnCtrl, decoration: const InputDecoration(hintText: 'Nombre')),
                const SizedBox(height: 12),
                TextFormField(controller: lnCtrl, decoration: const InputDecoration(hintText: 'Apellido')),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: bd,
                      firstDate: DateTime(1940),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setDState(() => bd = d);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(hintText: 'Nacimiento'),
                    child: Text(DateFormat('dd/MM/yyyy').format(bd)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: gender,
                  decoration: const InputDecoration(hintText: 'Género'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Masculino')),
                    DropdownMenuItem(value: 2, child: Text('Femenino')),
                    DropdownMenuItem(value: 3, child: Text('Otro')),
                  ],
                  onChanged: (v) => setDState(() => gender = v ?? 1),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancelar', style: TextStyle(color: AppTheme.textSec(context))),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final msg = await context.read<ProfileProvider>().updateProfile(
                  firstName: fnCtrl.text.trim(),
                  lastName: lnCtrl.text.trim(),
                  birthDate: bd,
                  gender: gender,
                );
                if (mounted && msg != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg), backgroundColor: AppTheme.success),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, ProfileProvider prof) {
    final curCtrl = TextEditingController();
    final newCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar Contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: curCtrl,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Contraseña actual'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Nueva contraseña'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: AppTheme.textSec(context))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await prof.changePassword(curCtrl.text, newCtrl.text);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg ?? 'Error al cambiar contraseña'),
                    backgroundColor: msg != null ? AppTheme.success : AppTheme.error,
                  ),
                );
              }
            },
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar tu sesión actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: AppTheme.textSec(context))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitStatsCard(BuildContext context) {
    return Consumer<HabitProvider>(builder: (_, hp, __) {
      final habits = hp.habits;
      final total = habits.length;

      if (total == 0) return const SizedBox();

      int daily = habits.where((h) => h.isDaily).length;
      int weekly = habits.where((h) => h.isWeekly).length;

      final topHabits = [...habits];
      topHabits.sort((a, b) {
        final statA = hp.getStatsForHabit(a.id)?.percentage ?? 0;
        final statB = hp.getStatsForHabit(b.id)?.percentage ?? 0;
        return statB.compareTo(statA);
      });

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
                const Icon(Icons.analytics_rounded, size: 18, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text('Mi Rendimiento ($total Hábitos)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                    )),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: Row(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 0,
                            centerSpaceRadius: 40,
                            sections: [
                              if (daily > 0) PieChartSectionData(color: AppTheme.primary, value: daily.toDouble(), title: '', radius: 12),
                              if (weekly > 0) PieChartSectionData(color: AppTheme.accent, value: weekly.toDouble(), title: '', radius: 12),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$total', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary(context))),
                            Text('Total', style: TextStyle(fontSize: 10, color: AppTheme.textMut(context))),
                          ],
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LegendItem(color: AppTheme.primary, label: 'Diarios', value: daily),
                        const SizedBox(height: 10),
                        _LegendItem(color: AppTheme.accent, label: 'Semanales', value: weekly),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Mejores Hábitos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 10),
            for (int i = 0; i < (topHabits.length > 3 ? 3 : topHabits.length); i++)
               _TopHabitRow(habit: topHabits[i], stats: hp.getStatsForHabit(topHabits[i].id), position: i + 1),
          ],
        ),
      );
    });
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int value;
  const _LegendItem({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: AppTheme.textSec(context), fontSize: 13)),
        const Spacer(),
        Text('$value', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary(context), fontSize: 13)),
      ],
    );
  }
}

class _TopHabitRow extends StatelessWidget {
  final Habit habit;
  final HabitStats? stats;
  final int position;
  
  const _TopHabitRow({required this.habit, required this.stats, required this.position});

  @override
  Widget build(BuildContext context) {
    final pct = stats?.percentage.clamp(0, 100) ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24, height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppTheme.primary.withAlpha(position == 1 ? 255 : 40), shape: BoxShape.circle),
            child: Text('$position', style: TextStyle(color: position == 1 ? Colors.white : AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(habit.name, style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Text('${pct.toStringAsFixed(0)}%', style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primary.withAlpha(150)),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(fontSize: 13, color: AppTheme.textSec(context))),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
