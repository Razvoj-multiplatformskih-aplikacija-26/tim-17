import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shift_calendar/shift_calendar.dart';
import 'package:shift_calendar/src/shift_calendar_api.g.dart';

const channel = 'dev.flutter.pigeon.shift_calendar.ShiftCalendarApi.addShift';

List<ShiftEvent> answerOnChannel(bool answer) {
  final requests = <ShiftEvent>[];
  const codec = ShiftCalendarApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, (message) async {
    final arguments = codec.decodeMessage(message)! as List<Object?>;
    requests.add(arguments.single! as ShiftEvent);
    return codec.encodeMessage([answer]);
  });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
  return requests;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final shift = CalendarShift(
    title: 'Radnik u magacinu',
    location: 'Delta Logistika, Beograd',
    description: 'Jutarnja smena, 8 h',
    start: DateTime.utc(2026, 12, 20, 7),
    end: DateTime.utc(2026, 12, 20, 15),
  );

  test('smena prelazi kanal sa svim podacima, a odgovor kalendara se vraća', () async {
    final requests = answerOnChannel(true);

    expect(await ChannelShiftCalendar().add(shift), ShiftCalendarOutcome.opened);
    final sent = requests.single;
    expect(
      (sent.title, sent.location, sent.description, sent.startMillis, sent.endMillis),
      (
        'Radnik u magacinu',
        'Delta Logistika, Beograd',
        'Jutarnja smena, 8 h',
        DateTime.utc(2026, 12, 20, 7).millisecondsSinceEpoch,
        DateTime.utc(2026, 12, 20, 15).millisecondsSinceEpoch,
      ),
    );
  });

  test('telefon bez aplikacije za kalendar javlja da mogućnost nije dostupna', () async {
    answerOnChannel(false);

    expect(await ChannelShiftCalendar().add(shift), ShiftCalendarOutcome.unavailable);
  });

  test('platforma bez implementacije registruje Dart klasu koja kaže da nije dostupno', () async {
    UnavailableShiftCalendar.registerWith();
    addTearDown(() => ShiftCalendarPlatform.instance = ChannelShiftCalendar());

    expect(await ShiftCalendarPlatform.instance.add(shift), ShiftCalendarOutcome.unavailable);
  });

  test('kanal bez primaoca baca grešku umesto da odgovori umesto platforme', () async {
    await expectLater(ChannelShiftCalendar().add(shift), throwsA(isA<PlatformException>()));
  });
}
