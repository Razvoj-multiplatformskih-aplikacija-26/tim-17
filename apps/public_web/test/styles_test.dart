import 'dart:io';
import 'dart:math' as math;

import 'package:design_tokens/design_tokens.dart';
import 'package:public_web/styles/site_styles.dart';
import 'package:test/test.dart';

double _channel(int value) {
  final c = value / 255;
  return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(String color) {
  final rgb = int.parse(color.substring(1), radix: 16);
  return 0.2126 * _channel(rgb >> 16 & 0xFF) + 0.7152 * _channel(rgb >> 8 & 0xFF) + 0.0722 * _channel(rgb & 0xFF);
}

double _contrast(String a, String b) {
  final (first, second) = (_luminance(a), _luminance(b));
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

void main() {
  test('boje i slova dolaze iz design_tokens, za obe šeme', () {
    expect(lightVariables['--color-primary'], cssColor(ColorTokens.light.primary));
    expect(darkVariables['--color-surface'], cssColor(ColorTokens.dark.surface));
    expect(darkVariables.keys, lightVariables.keys);
    expect(sizeVariables['--type-display-size'], '${TypeScale.displaySmall.size / 16}rem');
    expect(sizeVariables['--font-body'], contains(FontFamilies.body));
  });

  test('boja zadržava providnost samo kada je ima', () {
    expect([cssColor(0xFF0A0B0C), cssColor(0xE6FFFFFF)], ['#0a0b0c', '#ffffffe6']);
  });

  for (final (scheme, variables) in [('svetla', lightVariables), ('tamna', darkVariables)]) {
    test('$scheme šema: tekst ima kontrast bar 4.5:1, a okvir fokusa bar 3:1', () {
      for (final (text, background) in [
        ('--color-on-surface', '--color-surface'),
        ('--color-on-surface', '--color-surface-container'),
        ('--color-on-surface-variant', '--color-surface'),
        ('--color-primary', '--color-surface'),
        ('--color-on-primary-container', '--color-primary-container'),
        ('--color-on-button', '--color-button'),
      ]) {
        expect(
          _contrast(variables[text]!, variables[background]!),
          greaterThanOrEqualTo(4.5),
          reason: '$text na $background',
        );
      }
      expect(_contrast(variables['--color-primary']!, variables['--color-surface']!), greaterThanOrEqualTo(3));
    });
  }

  test('font na vebu je isti kao u aplikacijama', () {
    for (final weight in ['Regular', 'SemiBold', 'Bold']) {
      expect(
        File('web/fonts/Inter-$weight.ttf').readAsBytesSync(),
        File('../../packages/ui/assets/fonts/inter/Inter-$weight.ttf').readAsBytesSync(),
      );
    }
  });
}
