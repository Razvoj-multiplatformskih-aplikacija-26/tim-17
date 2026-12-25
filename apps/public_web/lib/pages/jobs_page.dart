import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class JobsPage extends StatelessComponent {
  const JobsPage({super.key});

  static const title = 'Poslovi · Jobly';

  @override
  Component build(BuildContext context) => const .fragment([
    Document.head(meta: {'description': 'Oglasi za privremene studentske poslove: pozicija, grad i satnica.'}),
    h1([.text('Poslovi')]),
    p(classes: 'lead', [.text('Oglase zadruge možeš da pregledaš u mobilnoj aplikaciji Jobly.')]),
  ]);
}
