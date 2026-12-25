import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class HomePage extends StatelessComponent {
  const HomePage({super.key});

  static const title = 'Jobly · Studentski poslovi';

  @override
  Component build(BuildContext context) => const .fragment([
    Document.head(
      meta: {
        'description': 'Privremeni poslovi za studente preko omladinske i studentske zadruge: grad, smena i satnica.',
      },
    ),
    section([
      h1([.text('Studentski poslovi na jednom mestu')]),
      p(classes: 'lead', [
        .text(
          'Privremeni poslovi preko omladinske i studentske zadruge. Oglase vidiš bez naloga, a prijavljuješ se u '
          'mobilnoj aplikaciji Jobly.',
        ),
      ]),
      a(href: '/poslovi', classes: 'button', [.text('Pogledaj poslove')]),
    ]),
    section([
      h2([.text('Kako do posla')]),
      ol([
        li([.text('Pronađi oglas koji ti odgovara po gradu, smeni i satnici.')]),
        li([.text('U aplikaciji pošalji prijavu sa kratkim motivacionim pismom.')]),
        li([.text('Prati stanje prijave u aplikaciji, i kada nemaš internet.')]),
      ]),
    ]),
  ]);
}
