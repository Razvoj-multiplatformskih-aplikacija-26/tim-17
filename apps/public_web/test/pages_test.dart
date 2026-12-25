import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:jaspr/server.dart' hide Document;
import 'package:public_web/main.server.options.dart';
import 'package:public_web/site.dart';
import 'package:test/test.dart';

void main() {
  late final Handler site;

  setUpAll(() {
    Jaspr.initializeApp(options: defaultServerOptions);
    site = pageForMissingFiles(const Site())(serveApp((request, render) => render(const Site())));
  });

  Future<({int status, Document page})> open(String address) async {
    final response = await site(Request('GET', Uri.parse('http://localhost:8084$address')));
    return (status: response.statusCode, page: parse(await response.readAsString()));
  }

  const pages = ['/', '/poslovi'];
  const missing = [
    '/nema-ovoga',
    '/nema-ovoga?iz=oglasa',
    '/poslovi/nema/ovoga',
    '/nema.html',
    '/nema.php',
    '/slika.png',
  ];

  for (final address in pages) {
    test('$address se otvara direktnom adresom', () async {
      final (:status, :page) = await open(address);
      expect(status, 200);
      expect(page.querySelector('header nav a[aria-current="page"]')?.attributes['href'], address);
    });
  }

  for (final address in missing) {
    test('$address daje stranicu „nije pronađena” sa statusom 404 i linkom ka svim poslovima', () async {
      final (:status, :page) = await open(address);
      expect(status, 404);
      expect(page.querySelector('h1')?.text, 'Stranica nije pronađena');
      expect(page.querySelector('main a[href="/poslovi"]'), isNotNull);
    });
  }

  for (final address in [...pages, missing.first]) {
    test('$address ima jezik, naslov, opis, delove stranice i pravilne nivoe naslova', () async {
      final (status: _, :page) = await open(address);
      expect(page.documentElement?.attributes['lang'], 'sr-Latn');
      expect(page.querySelectorAll('title').single.text, isNotEmpty);
      expect(page.querySelectorAll('meta[name="description"]').single.attributes['content'], isNotEmpty);
      for (final part in ['header', 'nav', 'main', 'footer']) {
        expect(page.querySelectorAll(part), hasLength(1), reason: part);
      }

      final levels = [for (final heading in page.querySelectorAll('h1, h2, h3, h4')) int.parse(heading.localName![1])];
      expect(levels.where((level) => level == 1), hasLength(1));
      expect(levels.first, 1);
      for (var i = 1; i < levels.length; i++) {
        expect(levels[i] - levels[i - 1], lessThanOrEqualTo(1), reason: '$levels');
      }

      expect(page.querySelectorAll('img:not([alt])'), isEmpty);
    });
  }

  test('svaka stranica ima svoj naslov i opis', () async {
    final opened = [
      for (final address in [...pages, missing.first]) (await open(address)).page,
    ];
    expect({for (final page in opened) page.querySelector('title')!.text}, hasLength(opened.length));
    expect({
      for (final page in opened) page.querySelector('meta[name="description"]')!.attributes['content'],
    }, hasLength(opened.length));
  });

  test('prvi link na stranici preskače navigaciju i ostaje na istoj adresi', () async {
    final (status: _, :page) = await open('/poslovi');
    final link = page.querySelector('body a')!;
    expect(link.attributes['href'], '/poslovi#sadrzaj');
    expect(page.querySelector('main')?.id, 'sadrzaj');
  });
}
