class ExperienceClock {
  static final DateTime start = DateTime(2023, 7, 10);

  static int days([DateTime? now]) {
    final end = now ?? DateTime.now();
    final today = DateTime(end.year, end.month, end.day);
    final begun = DateTime(start.year, start.month, start.day);
    final count = today.difference(begun).inDays;
    return count < 0 ? 0 : count;
  }

  static double years([DateTime? now]) => days(now) / 365.2425;

  static String yearsText([DateTime? now]) => years(now).toStringAsFixed(2);

  static String yearsShort([DateTime? now]) => years(now).toStringAsFixed(1);

  static Duration untilNextDay([DateTime? now]) {
    final current = now ?? DateTime.now();
    final next = DateTime(current.year, current.month, current.day + 1);
    final wait = next.difference(current);
    return wait.isNegative ? const Duration(seconds: 1) : wait;
  }
}
