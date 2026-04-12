/// Entidad de dominio que representa un hábito.
/// No tiene dependencias de framework ni serialización.
class Habit {
  final int id;
  final String name;
  final String description;
  final String frequency;
  final int frequencyCount;
  final String frequencyDays;
  final int todayProgress;
  final DateTime startDate;
  final bool isActive;

  const Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.frequency,
    required this.frequencyCount,
    required this.frequencyDays,
    required this.todayProgress,
    required this.startDate,
    required this.isActive,
  });

  /// Indica si el hábito es de frecuencia diaria.
  bool get isDaily => frequency.toLowerCase() == 'diario';

  /// Indica si el hábito es de frecuencia semanal.
  bool get isWeekly => frequency.toLowerCase() == 'semanal';
}
