import 'package:domain/domain.dart';

extension ApplicationStatusLabel on ApplicationStatus {
  String get label => switch (this) {
    ApplicationStatus.pending => 'Na čekanju',
    ApplicationStatus.accepted => 'Prihvaćena',
    ApplicationStatus.rejected => 'Odbijena',
    ApplicationStatus.completed => 'Završena',
    ApplicationStatus.withdrawn => 'Povučena',
  };

  String get groupLabel => switch (this) {
    ApplicationStatus.pending => 'Na čekanju',
    ApplicationStatus.accepted => 'Prihvaćene',
    ApplicationStatus.rejected => 'Odbijene',
    ApplicationStatus.completed => 'Završene',
    ApplicationStatus.withdrawn => 'Povučene',
  };
}
