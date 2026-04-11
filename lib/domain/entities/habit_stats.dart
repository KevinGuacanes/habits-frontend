/// Entidad de dominio que representa las estadísticas de un hábito.
class HabitStats {
  final String habitName;
  final double percentage;
  final int daysFulfilled;
  final bool checkedToday;

  const HabitStats({
    required this.habitName,
    required this.percentage,
    required this.daysFulfilled,
    this.checkedToday = false,
  });
}
