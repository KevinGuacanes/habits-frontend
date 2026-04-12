import 'package:flutter/material.dart';
import '../../domain/repositories/habit_repository.dart';

import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';
import '../../domain/usecases/get_habits.dart';
import '../../core/services/token_service.dart';
import '../../domain/usecases/create_habit.dart';
import '../../domain/usecases/update_habit.dart';
import '../../domain/usecases/delete_habit.dart';
import '../../domain/usecases/check_habit.dart';
import '../../domain/usecases/get_habit_stats.dart';
import '../../core/errors/exceptions.dart';

/// Estados posibles de la lista de hábitos.
enum HabitState { initial, loading, loaded, error }

/// Provider central con gestión de filtros, estadísticas y estado.
class HabitProvider extends ChangeNotifier {
  final GetHabits getHabitsUseCase;
  final CreateHabit createHabitUseCase;
  final UpdateHabit updateHabitUseCase;
  final DeleteHabit deleteHabitUseCase;
  final CheckHabit checkHabitUseCase;
  final GetHabitStats getHabitStatsUseCase;
  
  final HabitRepository habitRepository;

  HabitProvider({
    required this.habitRepository,
    required this.getHabitsUseCase,
    required this.createHabitUseCase,
    required this.updateHabitUseCase,
    required this.deleteHabitUseCase,
    required this.checkHabitUseCase,
    required this.getHabitStatsUseCase,
  });

  // ─── Estado de la lista ───
  HabitState _state = HabitState.initial;
  HabitState get state => _state;

  List<Habit> _rawHabits = [];
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // ─── Paginación ───
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalRecords = 0;
  bool get hasNextPage => _currentPage < _totalPages;
  bool get hasPreviousPage => _currentPage > 1;
  int get currentPage => _currentPage;
  int get totalRecords => _totalRecords;

  // ─── Calendario e Historial ───
  Set<DateTime> _serverCompletedDates = {};
  Set<DateTime> get serverCompletedDates => _serverCompletedDates;

  Set<DateTime> _localSelectedDates = {};
  Set<DateTime> get localSelectedDates => _localSelectedDates;

  bool _isLoadingHistory = false;
  bool get isLoadingHistory => _isLoadingHistory;

  // ─── Filtros ───
  bool? _isActiveFilter = true;
  String? _frequencyFilter;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _sortBy = 'newest';
  String _searchQuery = '';

  bool? get isActiveFilter => _isActiveFilter;
  String? get frequencyFilter => _frequencyFilter;
  DateTime? get dateFrom => _dateFrom;
  DateTime? get dateTo => _dateTo;
  String get sortBy => _sortBy;
  String get searchQuery => _searchQuery;

  bool get hasActiveFilters =>
      _isActiveFilter != true ||
      _frequencyFilter != null ||
      _dateFrom != null ||
      _dateTo != null ||
      _sortBy != 'newest' ||
      _searchQuery.isNotEmpty;

  int get activeFiltersCount {
    int count = 0;
    if (_isActiveFilter != true) count++;
    if (_frequencyFilter != null) count++;
    if (_dateFrom != null || _dateTo != null) count++;
    if (_sortBy != 'newest') count++;
    return count;
  }

  // ─── Stats por hábito (cache) ───
  final Map<int, HabitStats> _habitsStats = {};
  bool _loadingAllStats = false;
  bool get loadingAllStats => _loadingAllStats;
  HabitStats? getStatsForHabit(int id) => _habitsStats[id];

  // ─── Stats para pantalla de detalle ───
  HabitStats? _currentStats;
  HabitStats? get currentStats => _currentStats;
  bool _loadingStats = false;
  bool get loadingStats => _loadingStats;

  // ─── Tracking de checks ───
  final Set<int> _checkedToday = {};
  bool isCheckedToday(int habitId) => _checkedToday.contains(habitId);

  // ─── Hábitos filtrados y ordenados ───
  List<Habit> get habits {
    var result = List<Habit>.from(_rawHabits);

    // Filtro por frecuencia (client-side)
    if (_frequencyFilter != null) {
      result = result.where((h) => h.frequency == _frequencyFilter).toList();
    }

    // Filtro por búsqueda de nombre (client-side)
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((h) => h.name.toLowerCase().contains(q)).toList();
    }

    // Filtro por rango de fechas (client-side)
    if (_dateFrom != null) {
      result = result
          .where((h) =>
              h.startDate.isAfter(_dateFrom!.subtract(const Duration(days: 1))))
          .toList();
    }
    if (_dateTo != null) {
      result = result
          .where((h) =>
              h.startDate.isBefore(_dateTo!.add(const Duration(days: 1))))
          .toList();
    }

    // Ordenamiento
    switch (_sortBy) {
      case 'oldest':
        result.sort((a, b) => a.startDate.compareTo(b.startDate));
      case 'newest':
        result.sort((a, b) => b.startDate.compareTo(a.startDate));
      case 'name':
        result
            .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case 'highest_pct':
        result.sort((a, b) {
          final aPct = _habitsStats[a.id]?.percentage ?? -1;
          final bPct = _habitsStats[b.id]?.percentage ?? -1;
          return bPct.compareTo(aPct);
        });
      case 'lowest_pct':
        result.sort((a, b) {
          final aPct = _habitsStats[a.id]?.percentage ?? 101;
          final bPct = _habitsStats[b.id]?.percentage ?? 101;
          return aPct.compareTo(bPct);
        });
    }

    return result;
  }

  int get displayedCount => habits.length;

  // ─── Setters de filtros ───
  void setIsActiveFilter(bool? value) {
    _isActiveFilter = value;
    loadHabits();
  }

  void setFrequencyFilter(String? value) {
    _frequencyFilter = value;
    notifyListeners();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    _dateFrom = from;
    _dateTo = to;
    notifyListeners();
  }

  void setSortBy(String value) {
    _sortBy = value;
    notifyListeners();
  }

  void clearAllFilters() {
    _isActiveFilter = true;
    _frequencyFilter = null;
    _dateFrom = null;
    _dateTo = null;
    _sortBy = 'newest';
    _searchQuery = '';
    loadHabits();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ─── Carga de hábitos ───
  Future<void> loadHabits({int page = 1, bool silent = false}) async {
    if (!silent) {
      _state = HabitState.loading;
      notifyListeners();
    }

    try {
      final result = await getHabitsUseCase(
        pageNumber: page,
        pageSize: TokenService.pageSize,
        isActive: _isActiveFilter,
      );
      _rawHabits = result.data;
      _currentPage = result.pageNumber;
      _totalPages = result.totalPages;
      _totalRecords = result.totalRecords;
      _state = HabitState.loaded;
      notifyListeners();

      // Cargar stats en background
      _loadAllHabitsStats();
    } catch (e) {
      _errorMessage = e.toString();
      _state = HabitState.error;
      notifyListeners();
    }
  }

  /// Carga las estadísticas de todos los hábitos visibles en paralelo.
  Future<void> _loadAllHabitsStats() async {
    _loadingAllStats = true;

    final futures = _rawHabits.map((habit) async {
      try {
        final stats = await getHabitStatsUseCase(habit.id);
        _habitsStats[habit.id] = stats;
        // Sincronizar estado de check de hoy desde el backend
        if (stats.checkedToday) {
          _checkedToday.add(habit.id);
        }
      } catch (_) {
        // Fallo individual no afecta los demás
      }
    });

    await Future.wait(futures);
    _loadingAllStats = false;
    notifyListeners();
  }

  /// Crea un nuevo hábito y recarga la lista.
  Future<bool> addHabit({
    required String name,
    required String description,
    required String frequency,
    required int frequencyCount,
    required String frequencyDays,
    required DateTime startDate,
  }) async {
    try {
      await createHabitUseCase(
        name: name,
        description: description,
        frequency: frequency,
        frequencyCount: frequencyCount,
        frequencyDays: frequencyDays,
        startDate: startDate,
      );
      await loadHabits();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Actualiza un hábito existente y recarga la lista.
  Future<bool> editHabit({
    required int id,
    required String name,
    required String description,
    required String frequency,
    required DateTime startDate,
  }) async {
    try {
      await updateHabitUseCase(
        id: id,
        name: name,
        description: description,
        frequency: frequency,
        startDate: startDate,
      );
      await loadHabits(page: _currentPage);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Elimina un hábito (borrado lógico) y recarga la lista.
  Future<bool> removeHabit(int id) async {
    try {
      await deleteHabitUseCase(id);
      await loadHabits(page: _currentPage);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Marca un hábito como cumplido hoy.
  Future<String?> markHabitDone(int id) async {
    try {
      final message = await checkHabitUseCase(id, DateTime.now());
      // Not add to checkedToday blindly, it depends on stats and loadHabits
      await loadStats(id, silent: true);
      await loadHabits(page: _currentPage, silent: true); // Update the habits list to get the new todayProgress
      return message;
    } on ConflictException catch (e) {
      await loadStats(id, silent: true);
      await loadHabits(page: _currentPage, silent: true);
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  /// Carga estadísticas para la pantalla de detalle.
  Future<void> loadStats(int id, {bool silent = false}) async {
    if (!silent) {
      _loadingStats = true;
      _currentStats = null;
      notifyListeners();
    }

    try {
      _currentStats = await getHabitStatsUseCase(id);
      // Sincronizar estado de check de hoy desde el backend
      if (_currentStats!.checkedToday) {
        _checkedToday.add(id);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    if (!silent) _loadingStats = false;
    notifyListeners();
  }

  // ─── LÓGICA DE HISTORIAL Y CALENDARIO ───

  /// Carga el historial del servidor y lo inicializa en la UI.
  Future<void> loadHabitHistory(int id) async {
    _isLoadingHistory = true;
    _serverCompletedDates.clear();
    _localSelectedDates.clear();
    notifyListeners();

    try {
      final dates = await habitRepository.getHabitHistory(id);
      _serverCompletedDates.addAll(dates);
    } catch (e) {
      _errorMessage = 'Error al cargar historial: $e';
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// Intercambia el estado local de selección de una fecha.
  void toggleHistoryDate(DateTime date) {
    // Normalizamos para comparar solo año-mes-dia
    final normalized = DateTime(date.year, date.month, date.day);
    if (_localSelectedDates.contains(normalized)) {
      _localSelectedDates.remove(normalized);
    } else {
      _localSelectedDates.add(normalized);
    }
    notifyListeners();
  }

  void clearHistorySelection() {
    _localSelectedDates.clear();
    notifyListeners();
  }

  /// Guarda el historial masivo local.
  Future<bool> saveHabitHistory(int id) async {
    if (_localSelectedDates.isEmpty) return true;

    _isLoadingHistory = true;
    notifyListeners();

    try {
      await habitRepository.bulkCheckHabit(id, _localSelectedDates.toList());
      // Recargar stats base y resetear local
      await loadStats(id);
      await loadHabitHistory(id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoadingHistory = false;
      notifyListeners();
      return false;
    }
  }
}
