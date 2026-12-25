import 'package:design_tokens/design_tokens.dart';
import 'package:jaspr/dom.dart' hide FontFamilies, Spacing;

String cssColor(int argb) {
  final rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  final alpha = argb >> 24 & 0xFF;
  return alpha == 0xFF ? '#$rgb' : '#$rgb${alpha.toRadixString(16).padLeft(2, '0')}';
}

Map<String, String> colorVariables(ColorTokens colors, JoblyTokens jobly, {required int button}) => {
  '--color-surface': cssColor(colors.surface),
  '--color-on-surface': cssColor(colors.onSurface),
  '--color-on-surface-variant': cssColor(colors.onSurfaceVariant),
  '--color-surface-container': cssColor(colors.surfaceContainer),
  '--color-primary': cssColor(colors.primary),
  '--color-primary-container': cssColor(colors.primaryContainer),
  '--color-on-primary-container': cssColor(colors.onPrimaryContainer),
  '--color-button': cssColor(button),
  '--color-on-button': cssColor(colors.onPrimary),
  '--color-separator': cssColor(jobly.separator),
  '--gradient-brand': 'linear-gradient(to top right, ${jobly.gradient.map(cssColor).join(', ')})',
};

final lightVariables = colorVariables(ColorTokens.light, JoblyTokens.light, button: ColorTokens.light.primary);
final darkVariables = colorVariables(ColorTokens.dark, JoblyTokens.dark, button: ColorTokens.dark.inversePrimary);

const _spacings = {
  'xs': Spacing.xs,
  'sm': Spacing.sm,
  'md': Spacing.md,
  'lg': Spacing.lg,
  'xl': Spacing.xl,
  'xxl': Spacing.xxl,
};

const _typeStyles = {
  'display': TypeScale.displaySmall,
  'headline': TypeScale.headlineSmall,
  'title': TypeScale.titleMedium,
  'body': TypeScale.bodyLarge,
  'small': TypeScale.bodyMedium,
  'label': TypeScale.labelLarge,
};

String _rem(double pixels) => '${pixels / 16}rem';

Map<String, String> get sizeVariables => {
  for (final MapEntry(:key, :value) in _spacings.entries) '--space-$key': _rem(value),
  '--radius-card': _rem(Radii.xl),
  '--font-body': "'${FontFamilies.body}', system-ui, sans-serif",
  for (final MapEntry(:key, :value) in _typeStyles.entries) ...{
    '--type-$key-size': _rem(value.size),
    '--type-$key-weight': '${value.weight}',
    '--type-$key-spacing': '${(value.letterSpacing / value.size).toStringAsFixed(3)}em',
  },
};

Map<String, String> typeStyle(String name, {required double lineHeight}) => {
  'font-size': 'var(--type-$name-size)',
  'font-weight': 'var(--type-$name-weight)',
  'letter-spacing': 'var(--type-$name-spacing)',
  'line-height': '$lineHeight',
};

List<StyleRule> get siteStyles => [
  css(':root').styles(raw: {'color-scheme': 'light dark', ...lightVariables, ...sizeVariables}),
  css.media(const MediaQuery.all(prefersColorScheme: .dark), [css(':root').styles(raw: darkVariables)]),
  css('*, *::before, *::after').styles(raw: {'box-sizing': 'border-box'}),
  css('body').styles(
    raw: {
      'margin': '0',
      'min-height': '100vh',
      'display': 'flex',
      'flex-direction': 'column',
      'color': 'var(--color-on-surface)',
      'background-color': 'var(--color-surface)',
      'font-family': 'var(--font-body)',
      ...typeStyle('body', lineHeight: 1.5),
    },
  ),
  css('h1, h2, h3').styles(raw: {'margin': '0 0 var(--space-md)', 'text-wrap': 'balance'}),
  css('h1').styles(raw: typeStyle('display', lineHeight: 1.1)),
  css('h2').styles(raw: typeStyle('headline', lineHeight: 1.25)),
  css('h3').styles(raw: typeStyle('title', lineHeight: 1.3)),
  css('p, ol, ul').styles(raw: {'margin': '0 0 var(--space-lg)', 'max-width': '42rem'}),
  css('a').styles(raw: {'color': 'var(--color-primary)', 'text-underline-offset': '0.15em'}),
  css(':focus-visible').styles(
    raw: {'outline': '3px solid var(--color-primary)', 'outline-offset': '3px', 'border-radius': 'var(--space-xs)'},
  ),
  css('main').styles(
    raw: {
      'flex': '1',
      'width': '100%',
      'max-width': '64rem',
      'margin': '0 auto',
      'padding': 'var(--space-xxl) var(--space-lg)',
    },
  ),
  css('main:focus').styles(raw: {'outline': 'none'}),
  css('main section').styles(raw: {'margin-bottom': 'var(--space-xxl)'}),
  css('.lead').styles(raw: {'color': 'var(--color-on-surface-variant)'}),
  css('.button').styles(
    raw: {
      'display': 'inline-flex',
      'align-items': 'center',
      'min-height': '3.125rem',
      'padding': '0 var(--space-xl)',
      'border-radius': '999px',
      'color': 'var(--color-on-button)',
      'background-color': 'var(--color-button)',
      'text-decoration': 'none',
      ...typeStyle('label', lineHeight: 1.25),
    },
  ),
];
