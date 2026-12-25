import 'package:design_tokens/design_tokens.dart';
import 'package:jaspr/dom.dart' hide ColorScheme;
import 'package:jaspr/server.dart';

import 'app.dart';
import 'styles/site_styles.dart';

class Site extends StatelessComponent {
  const Site({super.key});

  @override
  Component build(BuildContext context) => Document(
    lang: 'sr-Latn',
    head: [
      for (final (scheme, colors) in [('light', ColorTokens.light), ('dark', ColorTokens.dark)])
        meta(
          name: 'theme-color',
          content: cssColor(colors.surface),
          attributes: {'media': '(prefers-color-scheme: $scheme)'},
        ),
      const link(rel: 'icon', href: '/favicon.svg', type: 'image/svg+xml'),
      const link(rel: 'stylesheet', href: '/fonts/fonts.css'),
    ],
    styles: siteStyles,
    body: const App(),
  );
}

Handler Function(Handler) pageForMissingFiles(Component site) =>
    (inner) => (request) async {
      final response = await inner(request);
      if (response.statusCode != 404 || response.mimeType == 'text/html') return response;
      final page = await renderComponent(site, request: request);
      return Response(page.statusCode, body: page.body, headers: page.headers);
    };
