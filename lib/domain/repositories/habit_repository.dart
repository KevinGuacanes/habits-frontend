import '../entities/habit.dart';
import '../entities/habit_stats.dart';
import '../entities/paged_result.dart';

/// Contrato abstracto del repositorio de hábitos.
/// Define las operaciones disponibles sin conocer la implementación.
abstract class HabitRepository {
  /// Obtiene los hábitos paginados.
  Future<PagedResult<Habit>> getHabits({
    int pageNumber = 1,
    int pageSize = 10,
    String sortOrder = 'desc',
    bool? isActive = true,
  });

  /// Crea un nuevo hábito.
  Future<Habit> createHabit({
    required String name,
    required String description,
    required String frequency,
    required int frequencyCount,
    required String frequencyDays,
    required DateTime startDate,
  });

  /// Actualiza un hábito existente.
  Future<Habit> updateHabit({
    required int id,
    required String name,
    required String description,
    required String frequency,
    required DateTime startDate,
  });

  /// Elimina (borrado lógico) un hábito por su ID.
  Future<void> deleteHabit(int id);

  /// Marca el cumplimiento de un hábito para una fecha dada.
  Future<String> checkHabit(int id, DateTime date);

  /// Obtiene las estadísticas de un hábito.
  Future<HabitStats> getHabitStats(int id);

  /// Obtiene el historial de fallos/aciertos.
  Future<List<DateTime>> getHabitHistory(int id);

  /// Sube selecciones múltiples de fechas al server.
  Future<String> bulkCheckHabit(int id, List<DateTime> dates);
}
