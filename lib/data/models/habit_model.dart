import '../../domain/entities/habit.dart';

/// Modelo de datos que extiende la entidad Habit con serialización JSON.
class HabitModel extends Habit {
  const HabitModel({
    required super.id,
    required super.name,
    required super.description,
    required super.frequency,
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
      startDate: DateTime.parse(json['startDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  /// Convierte a Map JSON para enviar al backend (POST).
  /// No incluye id, isActive ni logs ya que son manejados por el backend.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'frequency': frequency,
      'startDate': startDate.toIso8601String(),
    };
  }
}
