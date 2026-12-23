import 'package:domain/domain.dart';

import 'ports/device_calendar.dart';

final class AddShiftToCalendar {
  const AddShiftToCalendar({required this.calendar});

  final DeviceCalendar calendar;

  bool offersFor(ApplicationRecord record) => record.status == ApplicationStatus.accepted;

  ShiftDetails shiftOf(ApplicationRecord record) {
    final job = record.job;
    return ShiftDetails(
      title: job.title,
      employer: job.employerName,
      location: '${job.employerName}, ${job.city}',
      start: job.startsAt,
      end: job.startsAt.add(Duration(hours: job.hoursPerShift)),
    );
  }

  Future<CalendarResult> call(ApplicationRecord record) async {
    if (!offersFor(record)) return CalendarResult.unavailable;
    return calendar.addShift(shiftOf(record));
  }
}
