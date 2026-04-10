/// Utilidades para manejo de fechas (días, semanas).
class DateHelpers {
  /// Retorna true si ambas fechas son el mismo día.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Retorna true si ambas fechas caen en la misma semana ISO (lunes a domingo).
  static bool isSameWeek(DateTime a, DateTime b) {
    final aMonday = a.subtract(Duration(days: a.weekday - 1));
    final bMonday = b.subtract(Duration(days: b.weekday - 1));
    return isSameDay(aMonday, bMonday);
  }

  /// Calcula el número de semanas completas entre dos fechas.
  static int weeksBetween(DateTime from, DateTime to) {
    final diff = to.difference(from).inDays;
    if (diff <= 0) return 1;
    return (diff / 7).ceil();
  }

  /// Formatea una fecha como dd/MM/yyyy.
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
