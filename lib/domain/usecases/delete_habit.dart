import '../repositories/habit_repository.dart';

/// Caso de uso: Eliminar (borrado lógico) un hábito.
class DeleteHabit {
  final HabitRepository repository;

  DeleteHabit(this.repository);

  Future<void> call(int id) {
    return repository.deleteHabit(id);
  }
}
