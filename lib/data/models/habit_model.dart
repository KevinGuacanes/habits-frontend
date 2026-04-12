import '../../domain/entities/habit.dart';

/// Modelo de datos que extiende la entidad Habit con serialización JSON.
class HabitModel extends Habit {
  const HabitModel({
    required super.id,
    required super.name,
    required super.description,
    required super.frequency,
    required super.frequencyCount,
    required super.frequencyDays,
    required super.todayProgress,
    required super.startDate,
    required super.isActive,
  });

  /// Crea un HabitModel desde un Map JSON del backend.
  factory HabitModel.fromJson(Map<String, dynamic> json) {
    return HabitModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      frequency: json['frequency'] as String? ?? 'Diario',
      frequencyCount: json['frequencyCount'] as int? ?? 1,
      frequencyDays: json['frequencyDays'] as String? ?? '',
      todayProgress: json['todayProgress'] as int? ?? 0,
      startDate: DateTime.parse(json['startDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  /// Convierte a Map JSON para enviar al backend (POST).
  /// No incluye id, isActive ni logs ya que son manejados por el backend.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description.isEmpty ? 'Sin descripción' : description,
      'frequency': frequency,
      'frequencyCount': frequencyCount,
      'frequencyDays': frequencyDays,
      'startDate': startDate.toIso8601String(),
    };
  }
}
