import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';

/// Card premium para cada hábito con barra de progreso integrada.
class HabitCard extends StatelessWidget {
  final Habit habit;
  final HabitStats? stats;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isCheckedToday;

  const HabitCard({
    super.key,
    required this.habit,
    this.stats,
    required this.onTap,
    required this.onDelete,
    this.isCheckedToday = false,
  });

  @override
  Widget build(BuildContext context) {
    final pct = stats?.percentage.clamp(0, 100) ?? 0;
    final gradient = habit.isDaily ? AppTheme.dailyGradient : AppTheme.weeklyGradient;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCheckedToday
                ? AppTheme.success.withAlpha(100)
                : habit.isActive
                    ? AppTheme.border(context)
                    : AppTheme.error.withAlpha(40),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 8, 10),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradient),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      habit.isDaily ? Icons.today_rounded : Icons.date_range_rounded,
                      color: Colors.white, size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(habit.name,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                                color: habit.isActive ? AppTheme.textPrimary(context) : AppTheme.textMut(context)),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 5),
                        Row(children: [
                          _Badge(label: habit.frequency, color: habit.isDaily ? AppTheme.primary : AppTheme.accent),
                          if (!habit.isActive) ...[const SizedBox(width: 6), _Badge(label: 'Inactivo', color: AppTheme.error)],
                          if (habit.isDaily) ...[
                            const SizedBox(width: 6), 
                            _Badge(
                              label: '${habit.todayProgress}/${habit.frequencyCount} Hoy', 
                              color: habit.todayProgress >= habit.frequencyCount ? AppTheme.success : AppTheme.warning
                            )
                          ] else if (habit.isWeekly && isCheckedToday) ...[
                            const SizedBox(width: 6), 
                            _Badge(label: '✓ Hoy', color: AppTheme.success)
                          ],
                        ]),
                      ],
                    ),
                  ),
                  if (stats != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _pctColor(pct.toDouble()).withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${pct.toStringAsFixed(0)}%',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _pctColor(pct.toDouble()))),
                    ),
                  if (habit.isActive)
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert_rounded, color: AppTheme.textMut(context), size: 20),
                      onSelected: (v) { if (v == 'delete') onDelete(); },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'delete', child: Row(children: [
                          Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 18),
                          SizedBox(width: 8),
                          Text('Eliminar', style: TextStyle(color: AppTheme.error)),
                        ])),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 6,
                      child: LinearProgressIndicator(
                        value: (pct / 100).toDouble().clamp(0.0, 1.0),
                        backgroundColor: AppTheme.border(context),
                        valueColor: AlwaysStoppedAnimation<Color>(_pctColor(pct.toDouble())),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        stats != null ? '${stats!.daysFulfilled} interacciones' : 'Cargando...',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMut(context)),
                      ),
                      Icon(Icons.chevron_right_rounded, color: AppTheme.textMut(context), size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _pctColor(double pct) {
    if (pct >= 75) return AppTheme.success;
    if (pct >= 50) return AppTheme.warning;
    return AppTheme.error;
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(40), width: 0.5),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
