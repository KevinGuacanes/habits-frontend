import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';
import '../../domain/entities/paged_result.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_remote_datasource.dart';

/// Implementación concreta del repositorio de hábitos.
/// Delega las operaciones al datasource remoto.
class HabitRepositoryImpl implements HabitRepository {
  final HabitRemoteDataSource remoteDataSource;

  HabitRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PagedResult<Habit>> getHabits({
    int pageNumber = 1,
    int pageSize = 10,
    String sortOrder = 'desc',
    bool? isActive = true,
  }) {
    return remoteDataSource.getHabits(
      pageNumber: pageNumber,
      pageSize: pageSize,
      sortOrder: sortOrder,
      isActive: isActive,
    );
  }

  @override
  Future<Habit> createHabit({
    required String name,
    required String description,
    required String frequency,
    required int frequencyCount,
    required String frequencyDays,
    required DateTime startDate,
  }) async {
    return remoteDataSource.createHabit({
      'name': name,
      'description': description,
      'frequency': frequency,
      'frequencyCount': frequencyCount,
      'frequencyDays': frequencyDays,
      'startDate': startDate.toIso8601String(),
    });
  }

  @override
  Future<Habit> updateHabit({
    required int id,
    required String name,
    required String description,
    required String frequency,
    required DateTime startDate,
  }) {
    return remoteDataSource.updateHabit(id, {
      'name': name,
      'description': description,
      'frequency': frequency,
      'startDate': startDate.toIso8601String(),
    });
  }

  @override
  Future<void> deleteHabit(int id) {
    return remoteDataSource.deleteHabit(id);
  }

  @override
  Future<String> checkHabit(int id, DateTime date) {
    return remoteDataSource.checkHabit(id, date);
  }

  @override
  Future<HabitStats> getHabitStats(int id) {
    return remoteDataSource.getHabitStats(id);
  }

  @override
  Future<List<DateTime>> getHabitHistory(int id) {
    return remoteDataSource.getHabitHistory(id);
  }

  @override
  Future<String> bulkCheckHabit(int id, List<DateTime> dates) {
    return remoteDataSource.bulkCheckHabit(id, dates);
  }
}
