// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:public_web/components/site_footer.dart' as _site_footer;
import 'package:public_web/components/site_header.dart' as _site_header;
import 'package:public_web/components/skip_link.dart' as _skip_link;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  styles: () => [
    ..._site_footer.SiteFooter.styles,
    ..._site_header.SiteHeader.styles,
    ..._skip_link.SkipLink.styles,
  ],
);
