import 'package:domain/domain.dart';

import 'failures.dart';
import 'serbian.dart';

const pendingLabel = 'Čeka slanje';
const refusedTitle = 'Server je odbio izmenu.';
const calendarUnavailableMessage = 'Dodavanje u kalendar nije dostupno na ovom uređaju.';
const applyNeedsConnectionMessage = 'Prijava na oglas traži vezu sa serverom, jer o slobodnom mestu odlučuje server.';

String _clock(DateTime local) => '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

String _when(DateTime instant, DateTime now) {
  final local = instant.toLocal();
  final today = now.toLocal();
  final sameDay = local.year == today.year && local.month == today.month && local.day == today.day;
  return sameDay ? _clock(local) : '${formatShortDate(local)} ${_clock(local)}';
}

String connectionStatus({required bool connected, required DateTime? refreshedAt, required DateTime now}) {
  if (connected) return refreshedAt == null ? 'Povezano' : 'Povezano · osveženo u ${_when(refreshedAt, now)}';
  return refreshedAt == null ? 'Nema veze sa serverom' : 'Nema veze sa serverom · podaci od ${_when(refreshedAt, now)}';
}

String? connectionReason(Object? failure) {
  if (failure == null) return null;
  final message = failureMessage(failure);
  return message == serverUnreachableMessage ? null : message;
}

String rejectedWithdrawalMessage(DomainError? reason) => switch (reason) {
  InvalidTransition(from: ApplicationStatus.rejected) =>
    'Povlačenje nije primenjeno: prijava je u međuvremenu odbijena.',
  InvalidTransition(from: ApplicationStatus.completed) => 'Povlačenje nije primenjeno: posao je u međuvremenu završen.',
  InvalidTransition() => 'Povlačenje nije primenjeno: stanje prijave se u međuvremenu promenilo.',
  NotFound() => 'Povlačenje nije primenjeno: prijava više ne postoji.',
  NotAllowed() => 'Povlačenje nije primenjeno: nemaš pravo na ovu izmenu.',
  _ => 'Povlačenje nije primenjeno.',
};

String waitingChangesMessage(int count) {
  final waiting = pluralize(count, one: 'izmena čeka', few: 'izmene čekaju', many: 'izmena čeka');
  final sent = pluralize(count, one: 'Biće poslata', few: 'Biće poslate', many: 'Biće poslato');
  return '$count $waiting slanje. $sent kada se isti student ponovo prijavi.';
}
