import '../entities/habit_stats.dart';
import '../repositories/habit_repository.dart';

/// Caso de uso: Obtener estadísticas de un hábito.
class GetHabitStats {
  final HabitRepository repository;

  GetHabitStats(this.repository);

  Future<HabitStats> call(int id) {
    return repository.getHabitStats(id);
  }
}
