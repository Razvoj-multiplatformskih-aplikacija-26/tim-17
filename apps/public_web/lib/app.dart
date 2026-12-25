import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'components/site_footer.dart';
import 'components/site_header.dart';
import 'components/skip_link.dart';
import 'pages/home_page.dart';
import 'pages/jobs_page.dart';
import 'pages/not_found_page.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) => .fragment([
    const SkipLink(),
    const SiteHeader(),
    main_(
      id: mainContentId,
      attributes: {'tabindex': '-1'},
      [
        Router(
          routes: [
            Route(path: '/', title: HomePage.title, builder: (context, state) => const HomePage()),
            Route(path: '/poslovi', title: JobsPage.title, builder: (context, state) => const JobsPage()),
          ],
          errorBuilder: (context, state) => const NotFoundPage(),
        ),
      ],
    ),
    const SiteFooter(),
  ]);
}
