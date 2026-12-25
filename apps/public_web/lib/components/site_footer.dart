import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../styles/site_styles.dart';

class SiteFooter extends StatelessComponent {
  const SiteFooter({super.key});

  @override
  Component build(BuildContext context) => const footer(classes: 'site-footer', [
    p([.text('Jobly je projekat iz predmeta Razvoj multiplatformskih aplikacija.')]),
  ]);

  @css
  static List<StyleRule> get styles => [
    css('.site-footer').styles(
      raw: {
        'padding': 'var(--space-xl) var(--space-lg)',
        'border-top': '1px solid var(--color-separator)',
        'color': 'var(--color-on-surface-variant)',
        ...typeStyle('small', lineHeight: 1.4),
      },
    ),
    css('.site-footer p').styles(raw: {'max-width': '62rem', 'margin': '0 auto'}),
  ];
}
