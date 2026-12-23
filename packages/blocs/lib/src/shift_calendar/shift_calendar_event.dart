part of 'shift_calendar_bloc.dart';

sealed class ShiftCalendarEvent {
  const ShiftCalendarEvent();
}

final class ShiftCalendarRequested extends ShiftCalendarEvent {
  const ShiftCalendarRequested(this.record);

  final ApplicationRecord record;
}
