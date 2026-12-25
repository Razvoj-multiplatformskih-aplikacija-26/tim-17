import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../styles/site_styles.dart';

class SiteHeader extends StatelessComponent {
  const SiteHeader({super.key});

  static const links = [(path: '/', label: 'Početna'), (path: '/poslovi', label: 'Poslovi')];

  @override
  Component build(BuildContext context) {
    final current = Uri.parse(context.url).path;
    return header(classes: 'site-header', [
      div(classes: 'site-header-row', [
        a(href: '/', classes: 'wordmark', attributes: {'aria-label': 'Jobly, početna'}, [.text('jobly')]),
        nav(
          attributes: {'aria-label': 'Glavni meni'},
          [
            for (final link in links)
              a(href: link.path, attributes: {'aria-current': ?_marker(link.path, current)}, [.text(link.label)]),
          ],
        ),
      ]),
    ]);
  }

  static String? _marker(String path, String current) {
    if (path == current) return 'page';
    return path != '/' && current.startsWith('$path/') ? 'true' : null;
  }

  @css
  static List<StyleRule> get styles => [
    css('.site-header').styles(raw: {'border-bottom': '1px solid var(--color-separator)'}),
    css('.site-header-row').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'align-items': 'center',
        'justify-content': 'space-between',
        'gap': 'var(--space-sm) var(--space-lg)',
        'max-width': '64rem',
        'margin': '0 auto',
        'padding': 'var(--space-sm) var(--space-lg)',
      },
    ),
    css('.wordmark').styles(
      raw: {
        'display': 'inline-flex',
        'align-items': 'center',
        'min-height': '2.75rem',
        'font-size': '1.75rem',
        'font-weight': '700',
        'letter-spacing': '-0.04em',
        'line-height': '1',
        'text-decoration': 'none',
        'color': 'transparent',
        'background-image': 'var(--gradient-brand)',
        'background-clip': 'text',
        '-webkit-background-clip': 'text',
      },
    ),
    css('.site-header nav').styles(raw: {'display': 'flex', 'gap': 'var(--space-xs)'}),
    css('.site-header nav a').styles(
      raw: {
        'display': 'inline-flex',
        'align-items': 'center',
        'min-height': '2.75rem',
        'padding': '0 var(--space-lg)',
        'border-radius': '999px',
        'color': 'var(--color-on-surface)',
        'text-decoration': 'none',
        ...typeStyle('label', lineHeight: 1.25),
      },
    ),
    css('.site-header nav a:hover').styles(raw: {'background-color': 'var(--color-surface-container)'}),
    css(
      '.site-header nav a[aria-current]',
    ).styles(raw: {'color': 'var(--color-on-primary-container)', 'background-color': 'var(--color-primary-container)'}),
    css.media(const MediaQuery.raw('(forced-colors: active)'), [
      css('.wordmark').styles(raw: {'color': 'LinkText', 'background-image': 'none'}),
      css('.site-header nav a[aria-current]').styles(raw: {'text-decoration': 'underline'}),
    ]),
  ];
}
