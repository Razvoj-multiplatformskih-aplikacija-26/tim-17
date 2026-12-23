enum CalendarResult { added, unavailable }

final class ShiftDetails {
  const ShiftDetails({
    required this.title,
    required this.employer,
    required this.location,
    required this.start,
    required this.end,
  });

  final String title;
  final String employer;
  final String location;
  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is ShiftDetails &&
      other.title == title &&
      other.employer == employer &&
      other.location == location &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(title, employer, location, start, end);

  @override
  String toString() => 'ShiftDetails($title, $employer, $location, $start, $end)';
}

abstract interface class DeviceCalendar {
  Future<CalendarResult> addShift(ShiftDetails shift);
}
