class ExperienceClock {
  static final DateTime start = DateTime(2023, 7, 10);

  /// Calendar years, months, and days elapsed since [start].
  static ({int years, int months, int days}) span([DateTime? now]) {
    final end = now ?? DateTime.now();
    final today = DateTime.utc(end.year, end.month, end.day);
    var totalMonths = (today.year - start.year) * 12 + today.month - start.month;
    if (today.day < start.day) totalMonths--;
    if (totalMonths < 0) return (years: 0, months: 0, days: 0);

    final anchor = DateTime.utc(start.year, start.month + totalMonths, start.day);
    return (
      years: totalMonths ~/ 12,
      months: totalMonths % 12,
      days: today.difference(anchor).inDays,
    );
  }

  /// Compact form for cards, e.g. "3Y 5M 19D".
  static String short([DateTime? now]) {
    final s = span(now);
    return '${s.years}Y ${s.months}M ${s.days}D';
  }

  /// Readable form for sentences, e.g. "3 years, 5 months, 19 days".
  static String long([DateTime? now]) {
    final s = span(now);
    String part(int value, String unit) => '$value $unit${value == 1 ? '' : 's'}';
    final parts = [
      if (s.years > 0) part(s.years, 'year'),
      if (s.months > 0) part(s.months, 'month'),
      if (s.days > 0) part(s.days, 'day'),
    ];
    return parts.isEmpty ? part(0, 'day') : parts.join(', ');
  }

  static Duration untilNextDay([DateTime? now]) {
    final current = now ?? DateTime.now();
    final next = DateTime(current.year, current.month, current.day + 1);
    final wait = next.difference(current);
    return wait.isNegative ? const Duration(seconds: 1) : wait;
  }
}
