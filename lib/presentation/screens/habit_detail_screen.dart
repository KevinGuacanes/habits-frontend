import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:confetti/confetti.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../config/theme.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/check_button.dart';

/// Pantalla de detalle con edición, confeti y stats mejorados.
class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen>
    with SingleTickerProviderStateMixin {
  bool _checking = false;
  late AnimationController _animCtrl;
  late ConfettiController _confettiCtrl;
  Habit? _habit;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 2));
    _animCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final h = ModalRoute.of(context)!.settings.arguments as Habit;
      _habit = h;
      context.read<HabitProvider>().loadStats(h.id);
      context.read<HabitProvider>().loadHabitHistory(h.id);
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  Future<void> _check(Habit h) async {
    if (_checking) return;
    final p = context.read<HabitProvider>();
    final isCompleted = h.isDaily ? h.todayProgress >= h.frequencyCount : p.isCheckedToday(h.id);
    if (isCompleted) return;

    setState(() => _checking = true);
    final msg = await p.markHabitDone(h.id);
    if (mounted) {
      final updatedHabit = p.habits.firstWhere((hab) => hab.id == h.id, orElse: () => h);
      setState(() {
        _habit = updatedHabit;
        _checking = false;
      });
      final nowCompleted = updatedHabit.isDaily ? updatedHabit.todayProgress >= updatedHabit.frequencyCount : p.isCheckedToday(updatedHabit.id);
      // 🎉 Launch confetti!
      if (nowCompleted) {
        _confettiCtrl.play();
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg ?? 'Hecho'),
          backgroundColor: nowCompleted ? AppTheme.success : null));
    }
  }

  Widget _anim(int i, Widget child) {
    final s = (i * 0.1).clamp(0.0, 0.6);
    final e = (s + 0.4).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut))),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut))),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = _habit ?? ModalRoute.of(context)!.settings.arguments as Habit;
    final grad = h.isDaily ? AppTheme.dailyGradient : AppTheme.weeklyGradient;
    final diasActivo = DateTime.now().difference(h.startDate).inDays + 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(h.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, size: 22),
            tooltip: 'Historial',
            onPressed: () => _showHistoryBottomSheet(context, h),
          ),
          if (h.isActive)
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 22),
              tooltip: 'Editar hábito',
              onPressed: () => _showEditDialog(context, h),
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── STATS PREMIUM ───
                _anim(0, _buildStatsCard(context, h, diasActivo)),
                const SizedBox(height: 16),
                
                // ─── INFO CARD ───
                _anim(1, Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: AppTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border(context))),
                  child: Column(children: [
                    _R(icon: Icons.description_rounded, label: 'Descripción',
                        value: h.description.isNotEmpty ? h.description : 'Sin descripción'),
                    _div(context),
                    _R(icon: h.isDaily ? Icons.today_rounded : Icons.date_range_rounded,
                        label: 'Frecuencia', value: '',
                        w: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(gradient: LinearGradient(colors: grad), borderRadius: BorderRadius.circular(8)),
                            child: Text(h.frequency, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)))),
                    _div(context),
                    _R(icon: Icons.calendar_today_rounded, label: 'Inicio',
                        value: DateFormat('dd/MM/yyyy').format(h.startDate)),
                    _div(context),
                    Row(children: [
                      Expanded(child: _R(icon: Icons.timer_outlined, label: 'Días activo', value: '$diasActivo días')),
                      const SizedBox(width: 16),
                      Expanded(child: _R(icon: Icons.power_settings_new_rounded, label: 'Estado', value: '',
                          w: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: (h.isActive ? AppTheme.success : AppTheme.error).withAlpha(20),
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(h.isActive ? 'Activo' : 'Inactivo',
                                  style: TextStyle(
                                      color: h.isActive ? AppTheme.success : AppTheme.error,
                                      fontSize: 12, fontWeight: FontWeight.w600))))),
                    ]),
                  ]),
                )),
                const SizedBox(height: 24),

                // BOTON DE MARCAR CUMPLIMIENTO
                if (h.isActive)
                  Builder(
                    builder: (context) {
                      final todayWeekday = DateTime.now().weekday;
                      final todayWeekdayC = todayWeekday == 7 ? 0 : todayWeekday;
                      final isDayEnabledForWeekly = !h.isWeekly || h.frequencyDays.split(',').map((e) => int.tryParse(e) ?? 0).contains(todayWeekdayC);

                      if (!isDayEnabledForWeekly) {
                        return _anim(2, Container(
                          width: double.infinity, padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: AppTheme.warning.withAlpha(20),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.warning.withAlpha(40))),
                          child: const Row(children: [
                            Icon(Icons.event_busy_rounded, color: AppTheme.warning, size: 20),
                            SizedBox(width: 10),
                            Expanded(child: Text('Este hábito no está programado para el día de hoy.',
                                style: TextStyle(color: AppTheme.warning, fontSize: 13))),
                          ]),
                        ));
                      }

                      return Consumer<HabitProvider>(builder: (_, p, _) {
                        final todayProgress = h.todayProgress;
                        final isCompleted = h.isDaily ? todayProgress >= h.frequencyCount : p.isCheckedToday(h.id);
                        String btnLabel = h.isDaily && !isCompleted 
                            ? 'Registrar (${todayProgress}/${h.frequencyCount})' 
                            : (isCompleted ? '¡Cumplido hoy!' : 'Marcar como cumplido');
                        
                        return Column(
                          children: [
                            _anim(2, CheckButton(
                                isCompleted: isCompleted,
                                isLoading: _checking,
                                label: btnLabel,
                                onPressed: () => _check(h))),
                            const SizedBox(height: 10),
                            _anim(2, Center(child: Text(
                              h.isDaily ? 'Puedes registrar hasta cumplir tu meta diaria' : 'Marca en cualquier día de la semana',
                              style: TextStyle(color: AppTheme.textMut(context), fontSize: 12),
                              textAlign: TextAlign.center,
                            ))),
                          ]
                        );
                      });
                    }
                  ),
                
                if (!h.isActive)
                  _anim(2, Container(
                    width: double.infinity, padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppTheme.error.withAlpha(15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.error.withAlpha(40))),
                    child: const Row(children: [
                      Icon(Icons.info_outline_rounded, color: AppTheme.error, size: 20),
                      SizedBox(width: 10),
                      Expanded(child: Text('Hábito inactivo. No puedes registrar cumplimiento.',
                          style: TextStyle(color: AppTheme.error, fontSize: 13))),
                    ]),
                  )),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // ─── CONFETTI OVERLAY ───
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiCtrl,
              blastDirection: pi / 2, // downward
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 20,
              minBlastForce: 8,
              emissionFrequency: 0.04,
              numberOfParticles: 25,
              gravity: 0.2,
              shouldLoop: false,
              colors: const [
                AppTheme.primary,
                AppTheme.accent,
                AppTheme.success,
                AppTheme.warning,
                Color(0xFFE040FB),
                Color(0xFF00E5FF),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  STATS CARD PREMIUM
  // ═══════════════════════════════════════════

  Widget _buildStatsCard(BuildContext context, Habit h, int diasActivo) {
    return Consumer<HabitProvider>(builder: (_, p, _) {
      final s = p.currentStats;
      final pct = (s?.percentage ?? 0).clamp(0.0, 100.0);
      final days = s?.daysFulfilled ?? 0;
      final normalized = pct / 100;

      Color progressColor;
      List<Color> gradient;
      String label;
      IconData labelIcon;
      if (pct >= 75) {
        progressColor = AppTheme.success;
        gradient = AppTheme.successGradient;
        label = '¡Excelente!';
        labelIcon = Icons.emoji_events_rounded;
      } else if (pct >= 50) {
        progressColor = AppTheme.warning;
        gradient = AppTheme.accentGradient;
        label = 'Buen ritmo';
        labelIcon = Icons.trending_up_rounded;
      } else if (pct >= 25) {
        progressColor = const Color(0xFFFF9800);
        gradient = [const Color(0xFFFF9800), const Color(0xFFFFB74D)];
        label = 'Puedes mejorar';
        labelIcon = Icons.trending_flat_rounded;
      } else {
        progressColor = AppTheme.error;
        gradient = AppTheme.deleteGradient;
        label = 'Necesita atención';
        labelIcon = Icons.trending_down_rounded;
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [gradient[0].withAlpha(12), gradient[1].withAlpha(6)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: progressColor.withAlpha(40)),
        ),
        child: p.loadingStats
            ? const SizedBox(height: 180, child: Center(child: CircularProgressIndicator(color: AppTheme.primary)))
            : Column(children: [
                Row(children: [
                  Icon(Icons.analytics_rounded, color: progressColor, size: 20),
                  const SizedBox(width: 8),
                  Text('Progreso de Cumplimiento',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
                ]),
                const SizedBox(height: 20),

                CircularPercentIndicator(
                  radius: 68, lineWidth: 10, percent: normalized,
                  center: Column(mainAxisSize: MainAxisSize.min, children: [
                    ShaderMask(
                      shaderCallback: (b) => LinearGradient(colors: gradient).createShader(b),
                      child: Text('${pct.toStringAsFixed(1)}%',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    Text('$days días', style: TextStyle(fontSize: 12, color: AppTheme.textSec(context))),
                  ]),
                  progressColor: progressColor,
                  backgroundColor: AppTheme.border(context),
                  circularStrokeCap: CircularStrokeCap.round,
                  animation: true, animationDuration: 800,
                ),
                const SizedBox(height: 18),

                // Label motivacional
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: progressColor.withAlpha(18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: progressColor.withAlpha(40)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(labelIcon, color: progressColor, size: 18),
                    const SizedBox(width: 6),
                    Text(label, style: TextStyle(color: progressColor, fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
                const SizedBox(height: 14),

                // Mini stats
                Row(children: [
                  Expanded(child: _StatTile(icon: Icons.check_circle_rounded, value: h.isDaily ? '${h.todayProgress}/${h.frequencyCount}' : '$days', label: h.isDaily ? 'Cumplidos Hoy' : 'Cumplidos', color: AppTheme.success)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatTile(icon: Icons.calendar_today_rounded, value: '$diasActivo', label: 'Días activo', color: AppTheme.primary)),
                ]),
              ]),
      );
    });
  }

  // ═══════════════════════════════════════════
  //  EDIT DIALOG (BottomSheet)
  // ═══════════════════════════════════════════

  void _showEditDialog(BuildContext context, Habit h) {
    final nameCtrl = TextEditingController(text: h.name);
    final descCtrl = TextEditingController(text: h.description);
    String freq = h.frequency;
    DateTime start = h.startDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border(context), borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 18),
              Row(children: [
                Container(width: 40, height: 40,
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: AppTheme.primaryGradient), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 20)),
                const SizedBox(width: 12),
                Text('Editar Hábito', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary(context))),
              ]),
              const SizedBox(height: 24),

              Text('Nombre', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary(context))),
              const SizedBox(height: 8),
              TextFormField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Nombre del hábito', prefixIcon: Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20))),
              const SizedBox(height: 18),

              Text('Descripción', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary(context))),
              const SizedBox(height: 8),
              TextFormField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Descripción')),
              const SizedBox(height: 18),

              Text('Frecuencia', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary(context))),
              const SizedBox(height: 10),
              Row(children: [
                _FQChip(label: 'Diario', icon: Icons.today_rounded, sel: freq == 'Diario', grad: AppTheme.dailyGradient, onTap: () => setBS(() => freq = 'Diario')),
                const SizedBox(width: 12),
                _FQChip(label: 'Semanal', icon: Icons.date_range_rounded, sel: freq == 'Semanal', grad: AppTheme.weeklyGradient, onTap: () => setBS(() => freq = 'Semanal')),
              ]),
              const SizedBox(height: 18),

              Text('Fecha de inicio', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary(context))),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final d = await showDatePicker(context: ctx, initialDate: start, firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (d != null) setBS(() => start = d);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppTheme.cardBgE(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border(context))),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_rounded, color: AppTheme.primary, size: 20),
                    const SizedBox(width: 12),
                    Text(DateFormat('dd/MM/yyyy').format(start), style: TextStyle(fontSize: 15, color: AppTheme.textPrimary(context))),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded, color: AppTheme.textMut(context)),
                  ]),
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(width: double.infinity, height: 52, child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppTheme.primaryGradient),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: AppTheme.primary.withAlpha(50), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final ok = await context.read<HabitProvider>().editHabit(
                      id: h.id, name: nameCtrl.text.trim(), description: descCtrl.text.trim(), frequency: freq, startDate: start,
                    );
                    if (!mounted) return;
                    if (ok) {
                      final currentContext = context;
                      setState(() {
                        _habit = Habit(id: h.id, name: nameCtrl.text.trim(), description: descCtrl.text.trim(), frequency: freq, frequencyCount: h.frequencyCount, frequencyDays: h.frequencyDays, todayProgress: h.todayProgress, startDate: start, isActive: h.isActive);
                      });
                      if (!mounted) return;
                      await currentContext.read<HabitProvider>().loadStats(h.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(currentContext).showSnackBar(const SnackBar(content: Text('¡Hábito actualizado! ✏️'), backgroundColor: AppTheme.success));
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al actualizar'), backgroundColor: AppTheme.error));
                    }
                  },
                  icon: const Icon(Icons.save_rounded, size: 20),
                  label: const Text('Guardar Cambios', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                ),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  void _showHistoryBottomSheet(BuildContext context, Habit h) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(ctx).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border(context), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildHistoryCard(ctx, h),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, Habit h) {
    return Consumer<HabitProvider>(builder: (_, p, __) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final start = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final freqDays = h.isWeekly
          ? h.frequencyDays.split(',').map((e) => int.tryParse(e) ?? 0).toSet()
          : <int>{};

      bool isEnabled(DateTime day) {
        final d = DateTime(day.year, day.month, day.day);
        if (d.isBefore(start) || d.isAfter(today)) return false;
        if (h.isWeekly && !freqDays.contains(d.weekday == 7 ? 0 : d.weekday)) return false;
        return true;
      }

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
                const Icon(Icons.history_rounded, size: 20, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text('Historial de Cumplimiento', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary(context))),
              ],
            ),
            const SizedBox(height: 16),
            if (p.isLoadingHistory)
              const Center(child: CircularProgressIndicator())
            else
              TableCalendar(
                focusedDay: today,
                firstDay: DateTime(today.year - 1),
                lastDay: today,
                availableCalendarFormats: const { CalendarFormat.month: 'Mes' },
                enabledDayPredicate: isEnabled,
                onDaySelected: (s, f) {
                  if (h.isActive && isEnabled(s)) p.toggleHistoryDate(s);
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (ctx, day, _) {
                    final d = DateTime(day.year, day.month, day.day);
                    if (!isEnabled(d)) return null;

                    bool isServerCompleted = p.serverCompletedDates.map((cd) => DateTime(cd.year, cd.month, cd.day)).contains(d);
                    bool isLocallySelected = p.localSelectedDates.map((cd) => DateTime(cd.year, cd.month, cd.day)).contains(d);

                    Color bg = AppTheme.error.withAlpha(30);
                    Color text = AppTheme.error;

                    if (isServerCompleted) {
                      bg = AppTheme.primary.withAlpha(40);
                      text = AppTheme.primary;
                    } else if (isLocallySelected) {
                      bg = AppTheme.success;
                      text = Colors.white;
                    }

                    return Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                      alignment: Alignment.center,
                      child: Text('${day.day}', style: TextStyle(color: text, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
              ),
            if (h.isActive && p.localSelectedDates.isNotEmpty) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final ok = await p.saveHabitHistory(h.id);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Historial guardado exitosamente'), backgroundColor: AppTheme.success));
                      
                      // Also refresh the habit info locally 
                      final updatedHabit = p.habits.firstWhere((hab) => hab.id == h.id, orElse: () => h);
                      setState(() {
                         _habit = updatedHabit;
                      });
                    }
                  },
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: Text('Guardar ${p.localSelectedDates.length} días'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                ),
              )
            ]
          ],
        ),
      );
    });
  }

  Widget _div(BuildContext ctx) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.border(ctx), height: 1));
}

// ═══════════════════════════════════════════
//  WIDGETS AUXILIARES
// ═══════════════════════════════════════════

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

class _StatTile extends StatelessWidget {
  final IconData icon; final String value; final String label; final Color color;
  const _StatTile({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(color: color.withAlpha(12), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withAlpha(30))),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context))),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSec(context), fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _FQChip extends StatelessWidget {
  final String label; final IconData icon; final bool sel; final List<Color> grad; final VoidCallback onTap;
  const _FQChip({required this.label, required this.icon, required this.sel, required this.grad, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
          gradient: sel ? LinearGradient(colors: grad) : null, color: sel ? null : AppTheme.cardBgE(context),
          borderRadius: BorderRadius.circular(12), border: Border.all(color: sel ? Colors.transparent : AppTheme.border(context))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: sel ? Colors.white : AppTheme.textMut(context), size: 18),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: sel ? Colors.white : AppTheme.textSec(context), fontWeight: sel ? FontWeight.w600 : FontWeight.normal, fontSize: 14)),
      ]),
    )));
  }
}
