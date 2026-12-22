import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/shift_calendar_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/tim17/jobly/shift_calendar/ShiftCalendarApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.tim17.jobly.shift_calendar'),
  ),
)
class ShiftEvent {
  ShiftEvent({
    required this.title,
    required this.location,
    required this.description,
    required this.startMillis,
    required this.endMillis,
  });

  String title;
  String location;
  String description;
  int startMillis;
  int endMillis;
}

@HostApi()
abstract class ShiftCalendarApi {
  bool addShift(ShiftEvent event);
}
