import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../core/services/token_service.dart';
import '../../domain/entities/user.dart';
import '../providers/admin_provider.dart';

/// Pantalla para gestionar usuarios (Bloquear/Desbloquear, Cambiar Contraseña)
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen>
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
                  const SizedBox(height: 24),
                  _anim(0, _buildFilterChips(admin)),
                  const SizedBox(height: 12),
                  ...admin.users.asMap().entries.map(
                    (e) => _anim(1 + e.key, _buildUserTile(context, admin, e.value)),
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
                'Gestión de Usuarios',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary(context),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Desliza para bloquear, toca para contraseña',
                style: TextStyle(color: AppTheme.textSec(context), fontSize: 13),
              ),
            ],
          ),
        ),
      ],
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
    final bool isSelf = user.id == TokenService.userId;

    Widget tile = Container(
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
                  user.displayName + (isSelf ? ' (Tú)' : ''),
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
        ],
      ),
    );

    // Envolvemos en GestureDetector para cambiar contraseña (si no soy yo mismo)
    tile = GestureDetector(
      onTap: isSelf ? null : () => _showChangePasswordDialog(context, admin, user),
      child: tile,
    );

    // Si soy yo mismo no me puedo eliminar/desactivar, así que no pongo Dismissible
    if (isSelf) {
      return tile;
    }

    return Dismissible(
      key: ValueKey('user_${user.id}_${user.isActive}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final msg = await admin.toggleUserStatus(user.id);
        if (mounted && msg != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppTheme.primary),
          );
        }
        return false; // Don't remove the item visually instantly, rely on state update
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
      child: tile,
    );
  }

  void _showChangePasswordDialog(BuildContext context, AdminProvider admin, User user) {
    final pwdCtrl = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text('Cambiar contraseña para @${user.username}'),
              content: TextField(
                controller: pwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nueva Contraseña',
                  prefixIcon: Icon(Icons.lock_reset),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: isSaving ? null : () async {
                    if (pwdCtrl.text.trim().isEmpty) return;
                    setState(() => isSaving = true);
                    final msg = await admin.changeUserPassword(user.id, pwdCtrl.text.trim());
                    if (context.mounted) {
                       Navigator.pop(ctx);
                       ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg ?? 'Contraseña cambiada'))
                       );
                    }
                  },
                  child: isSaving 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Text('Guardar'),
                ),
              ],
            );
          }
        );
      }
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _MiniChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withAlpha(25) : AppTheme.cardBgE(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor.withAlpha(100) : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? activeColor : AppTheme.textSec(context),
          ),
        ),
      ),
    );
  }
}
