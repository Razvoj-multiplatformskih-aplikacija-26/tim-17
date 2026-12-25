import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:texts/texts.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  test('pluralize bira oblik po srpskim pravilima', () {
    String posao(int n) => pluralize(n, one: 'posao', few: 'posla', many: 'poslova');
    expect([posao(1), posao(3), posao(5), posao(11), posao(21)], ['posao', 'posla', 'poslova', 'poslova', 'posao']);
  });

  test('broj oglasa i satnica imaju isti zapis u svim klijentima', () {
    expect(
      [jobsCountLabel(1), jobsCountLabel(3), jobsCountLabel(12), jobsCountLabel(21)],
      ['1 oglas', '3 oglasa', '12 oglasa', '21 oglas'],
    );
    expect(hourlyPayLabel(450), '450 RSD/h');
  });

  test('datum i vreme se pišu po lokalnom vremenu, sa vodećim nulama', () {
    final instant = DateTime(2027, 1, 5, 8, 7).toUtc();
    expect(formatShortDate(instant), '5. jan');
    expect(formatDateTime(instant), '5. jan u 08:07');
  });

  test('svaka vrednost iz domena ima svoj natpis', () {
    for (final labels in [
      [for (final value in JobCategory.values) value.label],
      [for (final value in WorkShift.values) value.label],
      [for (final value in PayType.values) value.label],
      [for (final value in JobSort.values) value.label],
      [for (final value in ApplicationStatus.values) value.label],
    ]) {
      expect(labels.toSet(), hasLength(labels.length));
      expect(labels, everyElement(isNotEmpty));
    }
  });

  test('poruka greške nosi granicu iz pravila', () {
    expect(
      const LetterTooShort(5, min: MotivationLetter.minLength).message,
      'Motivaciono pismo mora imati bar 20 znakova (sada 5).',
    );
  });

  test('poruka razlikuje prekid veze od odbijenog zahteva', () {
    expect(
      failureMessage(const RepositoryException('offline', failure: RepositoryFailure.unreachable)),
      serverUnreachableMessage,
    );
    expect(
      failureMessage(const RepositoryException('refused', failure: RepositoryFailure.refused)),
      isNot(serverUnreachableMessage),
    );
  });
}
