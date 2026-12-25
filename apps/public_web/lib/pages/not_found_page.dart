import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

class NotFoundPage extends StatelessComponent {
  const NotFoundPage({super.key});

  @override
  Component build(BuildContext context) {
    context.setStatusCode(404);
    return const .fragment([
      Document.head(
        title: 'Stranica nije pronađena · Jobly',
        meta: {'description': 'Ova adresa ne postoji. Svi oglasi su na stranici Poslovi.'},
      ),
      h1([.text('Stranica nije pronađena')]),
      p(classes: 'lead', [.text('Na ovoj adresi nema ničega. Možda je pogrešno upisana ili je oglas uklonjen.')]),
      a(href: '/poslovi', classes: 'button', [.text('Pogledaj sve poslove')]),
    ]);
  }
}
