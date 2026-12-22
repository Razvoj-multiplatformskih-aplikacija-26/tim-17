import 'shift_calendar_api.g.dart';

enum ShiftCalendarOutcome { opened, unavailable }

final class CalendarShift {
  const CalendarShift({
    required this.title,
    required this.location,
    required this.description,
    required this.start,
    required this.end,
  });

  final String title;
  final String location;
  final String description;
  final DateTime start;
  final DateTime end;
}

abstract interface class ShiftCalendar {
  Future<ShiftCalendarOutcome> add(CalendarShift shift);
}

abstract final class ShiftCalendarPlatform {
  static ShiftCalendar instance = ChannelShiftCalendar();
}

final class ChannelShiftCalendar implements ShiftCalendar {
  ChannelShiftCalendar({ShiftCalendarApi? api}) : _api = api ?? ShiftCalendarApi();

  final ShiftCalendarApi _api;

  @override
  Future<ShiftCalendarOutcome> add(CalendarShift shift) async {
    final event = ShiftEvent(
      title: shift.title,
      location: shift.location,
      description: shift.description,
      startMillis: shift.start.millisecondsSinceEpoch,
      endMillis: shift.end.millisecondsSinceEpoch,
    );
    return await _api.addShift(event) ? ShiftCalendarOutcome.opened : ShiftCalendarOutcome.unavailable;
  }
}

final class UnavailableShiftCalendar implements ShiftCalendar {
  static void registerWith() => ShiftCalendarPlatform.instance = UnavailableShiftCalendar();

  @override
  Future<ShiftCalendarOutcome> add(CalendarShift shift) async => ShiftCalendarOutcome.unavailable;
}
