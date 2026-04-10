/// Entidad de dominio que representa las estadísticas de un hábito.
class HabitStats {
  final String habitName;
  final double percentage;
  final int daysFulfilled;

  const HabitStats({
    required this.habitName,
    required this.percentage,
    required this.daysFulfilled,
  });
}
