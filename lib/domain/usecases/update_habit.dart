import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

/// Caso de uso: Actualizar un hábito existente.
class UpdateHabit {
  final HabitRepository repository;

  UpdateHabit(this.repository);

  Future<Habit> call({
    required int id,
    required String name,
    required String description,
    required String frequency,
    required DateTime startDate,
  }) {
    return repository.updateHabit(
      id: id,
      name: name,
      description: description,
      frequency: frequency,
      startDate: startDate,
    );
  }
}
