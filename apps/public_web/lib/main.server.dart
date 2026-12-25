import 'package:jaspr/server.dart';

import 'main.server.options.dart';
import 'site.dart';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);
  ServerApp.addMiddleware(pageForMissingFiles(const Site()));
  runApp(const Site());
}
