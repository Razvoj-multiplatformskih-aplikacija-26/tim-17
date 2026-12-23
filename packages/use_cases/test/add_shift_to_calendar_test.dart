import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_fakes.dart';

final class RecordingCalendar implements DeviceCalendar {
  RecordingCalendar(this.answer);

  final CalendarResult answer;
  final shifts = <ShiftDetails>[];

  @override
  Future<CalendarResult> addShift(ShiftDetails shift) async {
    shifts.add(shift);
    return answer;
  }
}

ApplicationRecord record(ApplicationStatus status) => ApplicationRecord(
  application: application('a1', 'j1', status: status),
  job: job('j1'),
  candidate: const Candidate(id: UserId('u-student'), fullName: 'Ana Ilić', faculty: '', email: '', phone: ''),
);

void main() {
  test('prihvaćena prijava upisuje smenu sa poslom, poslodavcem, mestom, početkom i krajem', () async {
    final calendar = RecordingCalendar(CalendarResult.added);
    final accepted = record(ApplicationStatus.accepted);

    expect(await AddShiftToCalendar(calendar: calendar)(accepted), CalendarResult.added);

    final job = accepted.job;
    expect(calendar.shifts, [
      ShiftDetails(
        title: 'Posao j1',
        employer: 'Firma',
        location: 'Firma, Beograd',
        start: job.startsAt,
        end: job.startsAt.add(Duration(hours: job.hoursPerShift)),
      ),
    ]);
  });

  test('uređaj bez kalendara javlja da mogućnost nije dostupna', () async {
    final calendar = RecordingCalendar(CalendarResult.unavailable);

    expect(
      await AddShiftToCalendar(calendar: calendar)(record(ApplicationStatus.accepted)),
      CalendarResult.unavailable,
    );
  });

  test('smena se nudi samo za prihvaćenu prijavu', () async {
    final calendar = RecordingCalendar(CalendarResult.added);
    final add = AddShiftToCalendar(calendar: calendar);

    for (final status in ApplicationStatus.values.where((s) => s != ApplicationStatus.accepted)) {
      expect(add.offersFor(record(status)), isFalse);
      expect(await add(record(status)), CalendarResult.unavailable);
    }
    expect(add.offersFor(record(ApplicationStatus.accepted)), isTrue);
    expect(calendar.shifts, isEmpty);
  });
}
