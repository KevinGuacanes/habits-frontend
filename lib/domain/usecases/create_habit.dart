import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

/// Caso de uso: Crear un nuevo hábito.
class CreateHabit {
  final HabitRepository repository;

  CreateHabit(this.repository);

  Future<Habit> call({
    required String name,
    required String description,
    required String frequency,
    required int frequencyCount,
    required String frequencyDays,
    required DateTime startDate,
  }) {
    return repository.createHabit(
      name: name,
      description: description,
      frequency: frequency,
      frequencyCount: frequencyCount,
      frequencyDays: frequencyDays,
      startDate: startDate,
    );
  }
}
