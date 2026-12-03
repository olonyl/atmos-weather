import 'dart:math' as math;

import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/sky_scene.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  group('text contrast (WCAG AA, 4.5:1)', () {
    const surfaces = {
      'page top': AtmosColors.backgroundTop,
      'page bottom': AtmosColors.backgroundBottom,
      'card': AtmosColors.surface,
    };

    for (final MapEntry(key: name, value: surface) in surfaces.entries) {
      test('body and muted text on $name', () {
        expect(
          contrast(AtmosColors.onSurface, surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(AtmosColors.onSurfaceMuted, surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(AtmosColors.primary, surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrast(AtmosColors.error, surface), greaterThanOrEqualTo(4.5));
      });
    }

    test('button label on the primary button', () {
      expect(
        contrast(AtmosColors.onPrimary, AtmosColors.primary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('notice banners', () {
      expect(
        contrast(AtmosColors.onErrorContainer, AtmosColors.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(AtmosColors.onInfoContainer, AtmosColors.infoContainer),
        greaterThanOrEqualTo(4.5),
      );
    });

    const palettes = {
      'day': SkyPalette.day,
      'night': SkyPalette.night,
      'dusk': SkyPalette.dusk,
    };
    for (final MapEntry(key: name, value: palette) in palettes.entries) {
      test('text on the $name sky', () {
        // topColor is the lightest part of the sky, where text sits.
        expect(
          contrast(palette.foreground, palette.topColor),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(palette.foregroundMuted, palette.topColor),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });

  test('control borders are visible (3:1, WCAG 1.4.11)', () {
    expect(
      contrast(AtmosColors.outline, AtmosColors.surface),
      greaterThanOrEqualTo(3),
    );
  });
}
