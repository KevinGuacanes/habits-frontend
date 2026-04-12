import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../providers/habit_provider.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';

class HabitPersonalStatsCard extends StatelessWidget {
  const HabitPersonalStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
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
