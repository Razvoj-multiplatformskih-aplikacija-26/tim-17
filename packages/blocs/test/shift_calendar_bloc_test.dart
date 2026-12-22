import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_jobs.dart';

final class AnsweringCalendar implements DeviceCalendar {
  AnsweringCalendar(this.answer);

  final Future<CalendarResult> Function() answer;

  @override
  Future<CalendarResult> addShift(ShiftDetails shift) => answer();
}

final accepted = ApplicationRecord(
  application: application('a1', 'j1', status: ApplicationStatus.accepted),
  job: job('j1'),
  candidate: const Candidate(id: UserId('u-student'), fullName: 'Ana', faculty: '', email: '', phone: ''),
);

const failure = RepositoryException('kanal');

ShiftCalendarBloc over(Future<CalendarResult> Function() answer) =>
    ShiftCalendarBloc(addShiftToCalendar: AddShiftToCalendar(calendar: AnsweringCalendar(answer)));

void main() {
  blocTest<ShiftCalendarBloc, ShiftCalendarState>(
    'dodavanje smene javlja ishod kalendara',
    build: () => over(() async => CalendarResult.added),
    act: (bloc) => bloc.add(ShiftCalendarRequested(accepted)),
    expect: () => const [ShiftCalendarAdding(), ShiftCalendarFinished(CalendarResult.added)],
  );

  blocTest<ShiftCalendarBloc, ShiftCalendarState>(
    'uređaj bez kalendara kaže da nije dostupno',
    build: () => over(() async => CalendarResult.unavailable),
    act: (bloc) => bloc.add(ShiftCalendarRequested(accepted)),
    expect: () => const [ShiftCalendarAdding(), ShiftCalendarFinished(CalendarResult.unavailable)],
  );

  blocTest<ShiftCalendarBloc, ShiftCalendarState>(
    'greška platforme ne ostavlja dugme u čekanju',
    build: () => over(() async => throw failure),
    act: (bloc) => bloc.add(ShiftCalendarRequested(accepted)),
    expect: () => const [ShiftCalendarAdding(), ShiftCalendarFailed(failure)],
  );
}
