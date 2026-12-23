import 'package:flutter/services.dart';
import 'package:shift_calendar/shift_calendar.dart';
import 'package:use_cases/use_cases.dart';

final class PluginDeviceCalendar implements DeviceCalendar {
  PluginDeviceCalendar({this.calendar});

  final ShiftCalendar? calendar;

  @override
  Future<CalendarResult> addShift(ShiftDetails shift) async {
    final event = CalendarShift(
      title: shift.title,
      location: shift.location,
      description: 'Smena preko Jobly-ja: ${shift.employer}',
      start: shift.start,
      end: shift.end,
    );
    try {
      return switch (await (calendar ?? ShiftCalendarPlatform.instance).add(event)) {
        ShiftCalendarOutcome.opened => CalendarResult.added,
        ShiftCalendarOutcome.unavailable => CalendarResult.unavailable,
      };
    } on PlatformException {
      return CalendarResult.unavailable;
    } on MissingPluginException {
      return CalendarResult.unavailable;
    }
  }
}
