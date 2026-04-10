import '../entities/habit.dart';
import '../entities/paged_result.dart';
import '../repositories/habit_repository.dart';

/// Caso de uso: Obtener lista paginada de hábitos.
class GetHabits {
  final HabitRepository repository;

  GetHabits(this.repository);

  Future<PagedResult<Habit>> call({
    int pageNumber = 1,
    int pageSize = 10,
    String sortOrder = 'desc',
    bool? isActive = true,
  }) {
    return repository.getHabits(
      pageNumber: pageNumber,
      pageSize: pageSize,
      sortOrder: sortOrder,
      isActive: isActive,
    );
  }
}
