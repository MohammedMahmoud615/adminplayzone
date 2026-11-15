class BlockedPeriodTimeHelper {
  static int? parseTime(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim().toUpperCase();

    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*(AM|PM)?$',
    ).firstMatch(text);

    if (match == null) return null;

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3);

    if (minute > 59 || hour > 23) return null;

    if (period == 'AM' && hour == 12) hour = 0;
    if (period == 'PM' && hour != 12) hour += 12;

    return hour * 60 + minute;
  }

  static String dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

static String formatHour(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final minute = minutes % 60;

  final period = hour < 12 ? 'ص' : 'م';

  final displayHour = hour % 12 == 0 ? 12 : hour % 12;

  return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
}

  static Set<int> workingDays(Map<String, dynamic> field) {
    final days = field['working_days'];

    if (days is! List || days.isEmpty) {
      return {1, 2, 3, 4, 5, 6, 7};
    }

    return days
        .map((e) => int.tryParse(e.toString()))
        .whereType<int>()
        .where((e) => e >= 1 && e <= 7)
        .toSet();
  }

  static List<DateTime> buildDates({
    required DateTime start,
    required DateTime end,
    required Map<String, dynamic> field,
    required bool allDays,
    required Set<int> selectedDays,
  }) {
    final working = workingDays(field);

    final allowedDays = allDays
        ? working
        : working.intersection(selectedDays);

    final dates = <DateTime>[];

    for (
      var date = DateTime(start.year, start.month, start.day);
      !date.isAfter(end);
      date = date.add(const Duration(days: 1))
    ) {
      if (allowedDays.contains(date.weekday)) {
        dates.add(date);
      }
    }

    return dates;
  }

  static List<int> buildHourlySlots(Map<String, dynamic> field) {
    final opening = parseTime(field['opening_time']);
    final closing = parseTime(field['closing_time']);

    if (opening == null || closing == null || closing <= opening) {
      return [];
    }

    final firstHour = ((opening + 59) ~/ 60) * 60;
    final slots = <int>[];

    for (
      var start = firstHour;
      start + 60 <= closing;
      start += 60
    ) {
      slots.add(start);
    }

    return slots;
  }

  static bool isOccupied({
    required int start,
    required int end,
    required List<DateTime> dates,
    required Map<String, List<Map<String, dynamic>>> bookedSlots,
  }) {
    for (final date in dates) {
      final records = bookedSlots[dateKey(date)];

      if (records == null) return true;

      for (final record in records) {
        final occupiedStart = parseTime(record['start_time']);
        final occupiedEnd = parseTime(record['end_time']);

        if (occupiedStart == null || occupiedEnd == null) continue;

        if (occupiedStart < end && occupiedEnd > start) {
          return true;
        }
      }
    }

    return false;
  }

  static bool isRangeAvailable({
    required int start,
    required int end,
    required List<int> slots,
    required List<DateTime> dates,
    required Map<String, List<Map<String, dynamic>>> bookedSlots,
  }) {
    if (end <= start || (end - start) % 60 != 0) return false;

    for (var current = start; current < end; current += 60) {
      if (!slots.contains(current)) return false;
    
      if (isOccupied(
        start: current,
        end: current + 60,
        dates: dates,
        bookedSlots: bookedSlots,
      )) {
        return false;
      }
    }

    return true;
  }
}