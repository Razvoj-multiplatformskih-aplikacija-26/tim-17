import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'shift_calendar_event.dart';
part 'shift_calendar_state.dart';

final class ShiftCalendarBloc extends Bloc<ShiftCalendarEvent, ShiftCalendarState> {
  ShiftCalendarBloc({required this.addShiftToCalendar}) : super(const ShiftCalendarIdle()) {
    on<ShiftCalendarRequested>(_onRequested);
  }

  final AddShiftToCalendar addShiftToCalendar;

  bool offersFor(ApplicationRecord record) => addShiftToCalendar.offersFor(record);

  Future<void> _onRequested(ShiftCalendarRequested event, Emitter<ShiftCalendarState> emit) async {
    if (state is ShiftCalendarAdding) return;
    emit(const ShiftCalendarAdding());
    try {
      emit(ShiftCalendarFinished(await addShiftToCalendar(event.record)));
    } on Exception catch (cause) {
      emit(ShiftCalendarFailed(cause));
    }
  }
}
