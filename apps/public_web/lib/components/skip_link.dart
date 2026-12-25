import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

const mainContentId = 'sadrzaj';

class SkipLink extends StatelessComponent {
  const SkipLink({super.key});

  @override
  Component build(BuildContext context) =>
      a(href: '${context.url}#$mainContentId', classes: 'skip-link', [.text('Preskoči na sadržaj')]);

  @css
  static List<StyleRule> get styles => [
    css('.skip-link').styles(
      raw: {
        'position': 'absolute',
        'top': 'var(--space-sm)',
        'left': 'var(--space-sm)',
        'z-index': '1',
        'padding': 'var(--space-md) var(--space-lg)',
        'border-radius': '999px',
        'color': 'var(--color-on-button)',
        'background-color': 'var(--color-button)',
      },
    ),
    css('.skip-link:not(:focus)').styles(raw: {'transform': 'translateY(-200%)'}),
  ];
}
