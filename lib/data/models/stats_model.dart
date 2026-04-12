import '../../domain/entities/habit_stats.dart';

/// Modelo de datos para estadísticas del hábito.
/// Parsea el porcentaje que viene como string "60%" del backend.
class StatsModel extends HabitStats {
  const StatsModel({
    required super.habitName,
    required super.percentage,
    required super.daysFulfilled,
    required super.expectedLogs,
    super.checkedToday,
  });

  /// Crea StatsModel desde JSON del endpoint /stats.
  /// El backend retorna: { "habit": "name", "porcentaje": "60%", "diasCumplidos": 6, "checkedToday": true, "expectedLogs": 10 }
  factory StatsModel.fromJson(Map<String, dynamic> json) {
    final porcentajeStr = json['porcentaje'] as String? ?? '0%';
    final percentage =
        double.tryParse(porcentajeStr.replaceAll('%', '')) ?? 0.0;

    return StatsModel(
      habitName: json['habit'] as String? ?? '',
      percentage: percentage,
      daysFulfilled: json['diasCumplidos'] as int? ?? 0,
      expectedLogs: json['expectedLogs'] as int? ?? 0,
      checkedToday: json['checkedToday'] as bool? ?? false,
    );
  }
}
