import '../repositories/habit_repository.dart';

/// Caso de uso: Marcar cumplimiento de un hábito.
class CheckHabit {
  final HabitRepository repository;

  CheckHabit(this.repository);

  Future<String> call(int id, DateTime date) {
    return repository.checkHabit(id, date);
  }
}
