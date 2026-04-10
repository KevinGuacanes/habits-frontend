import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/theme.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/stats_indicator.dart';
import '../widgets/check_button.dart';

/// Pantalla de detalle adaptable a tema.
class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> with SingleTickerProviderStateMixin {
  bool _checking = false;
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _animCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final h = ModalRoute.of(context)!.settings.arguments as Habit;
      context.read<HabitProvider>().loadStats(h.id);
    });
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  Future<void> _check(Habit h) async {
    setState(() => _checking = true);
    final p = context.read<HabitProvider>();
    final msg = await p.markHabitDone(h.id);
    if (mounted) {
      setState(() => _checking = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg ?? 'Hecho'), backgroundColor: p.isCheckedToday(h.id) ? AppTheme.success : null));
      await p.loadStats(h.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = ModalRoute.of(context)!.settings.arguments as Habit;
    final grad = h.isDaily ? AppTheme.dailyGradient : AppTheme.weeklyGradient;

    return Scaffold(
      appBar: AppBar(title: Text(h.name)),
      body: FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Consumer<HabitProvider>(builder: (_, p, _) {
              final s = p.currentStats;
              return StatsIndicator(percentage: s?.percentage ?? 0, daysFulfilled: s?.daysFulfilled ?? 0, isLoading: p.loadingStats);
            }),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppTheme.cardBg(context), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border(context))),
              child: Column(children: [
                _R(icon: Icons.description_rounded, label: 'Descripción', value: h.description.isNotEmpty ? h.description : 'Sin descripción'),
                _div(context),
                _R(icon: h.isDaily ? Icons.today_rounded : Icons.date_range_rounded, label: 'Frecuencia', value: '',
                    w: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(gradient: LinearGradient(colors: grad), borderRadius: BorderRadius.circular(8)),
                        child: Text(h.frequency, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)))),
                _div(context),
                _R(icon: Icons.calendar_today_rounded, label: 'Inicio', value: DateFormat('dd/MM/yyyy').format(h.startDate)),
                _div(context),
                _R(icon: Icons.timer_outlined, label: 'Días activo', value: '${DateTime.now().difference(h.startDate).inDays + 1} días'),
                _div(context),
                _R(icon: Icons.power_settings_new_rounded, label: 'Estado', value: '',
                    w: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: (h.isActive ? AppTheme.success : AppTheme.error).withAlpha(20), borderRadius: BorderRadius.circular(8)),
                        child: Text(h.isActive ? 'Activo' : 'Inactivo', style: TextStyle(color: h.isActive ? AppTheme.success : AppTheme.error, fontSize: 12, fontWeight: FontWeight.w600)))),
              ]),
            ),
            const SizedBox(height: 24),
            if (h.isActive) Consumer<HabitProvider>(builder: (_, p, _) => CheckButton(isChecked: p.isCheckedToday(h.id), isLoading: _checking, onPressed: () => _check(h))),
            if (h.isActive) ...[const SizedBox(height: 10), Center(child: Text(
              h.isDaily ? 'Puedes marcar una vez al día' : 'Marca en cualquier día de la semana',
              style: TextStyle(color: AppTheme.textMut(context), fontSize: 12), textAlign: TextAlign.center,
            ))],
            if (!h.isActive) Container(
              width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.error.withAlpha(15), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.error.withAlpha(40))),
              child: const Row(children: [
                Icon(Icons.info_outline_rounded, color: AppTheme.error, size: 20),
                SizedBox(width: 10),
                Expanded(child: Text('Hábito inactivo. No puedes registrar cumplimiento.', style: TextStyle(color: AppTheme.error, fontSize: 13))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _div(BuildContext ctx) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.border(ctx), height: 1));
}

class _R extends StatelessWidget {
  final IconData icon; final String label; final String value; final Widget? w;
  const _R({required this.icon, required this.label, required this.value, this.w});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(color: AppTheme.primary.withAlpha(25), borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: AppTheme.primary, size: 17)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: AppTheme.textMut(context), fontSize: 11)),
        const SizedBox(height: 2),
        w ?? Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textPrimary(context))),
      ])),
    ]);
  }
}
