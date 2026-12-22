part of 'shift_calendar_bloc.dart';

sealed class ShiftCalendarState extends Equatable {
  const ShiftCalendarState();

  @override
  List<Object?> get props => [];

  @override
  String toString() => '$runtimeType';
}

final class ShiftCalendarIdle extends ShiftCalendarState {
  const ShiftCalendarIdle();
}

final class ShiftCalendarAdding extends ShiftCalendarState {
  const ShiftCalendarAdding();
}

final class ShiftCalendarFinished extends ShiftCalendarState {
  const ShiftCalendarFinished(this.result);

  final CalendarResult result;

  @override
  List<Object?> get props => [result];

  @override
  String toString() => 'ShiftCalendarFinished(${result.name})';
}

final class ShiftCalendarFailed extends ShiftCalendarState {
  const ShiftCalendarFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
