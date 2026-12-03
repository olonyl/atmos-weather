import 'package:flutter/widgets.dart';

/// Colors for a [SkyScene]. Const so scenes can share one instance and the
/// painter can compare palettes cheaply.
class SkyPalette {
  const SkyPalette({
    required this.sky,
    required this.skyStops,
    required this.far,
    required this.mid,
    required this.near,
    required this.foreground,
    required this.foregroundMuted,
    this.horizonGlow,
    this.sun,
    this.stars = false,
  });

  final List<Color> sky;
  final List<double> skyStops;
  final Color far;
  final Color mid;
  final Color near;

  /// Text color for content placed on the scene.
  final Color foreground;
  final Color foregroundMuted;

  final Color? horizonGlow;
  final Color? sun;
  final bool stars;

  /// The lightest part of the sky, where text sits. Contrast is checked
  /// against it.
  Color get topColor => sky.first;

  /// Sunset behind mountains, used on the login screen.
  static const dusk = SkyPalette(
    sky: [
      Color(0xFF0C1B42),
      Color(0xFF2A3A7C),
      Color(0xFF7D5A93),
      Color(0xFFEE9F78),
    ],
    skyStops: [0, 0.45, 0.72, 1],
    far: Color(0xFF3A4B86),
    mid: Color(0xFF263769),
    near: Color(0xFF14224A),
    foreground: Color(0xFFFFFFFF),
    foregroundMuted: Color(0xFFDCE7FF),
    horizonGlow: Color(0x66FFB26B),
    sun: Color(0xFFFFE9A8),
    stars: true,
  );

  /// Current conditions after dark.
  static const night = SkyPalette(
    sky: [Color(0xFF1B2A5E), Color(0xFF30336E), Color(0xFF59437A)],
    skyStops: [0, 0.6, 1],
    far: Color(0xFF3B4686),
    mid: Color(0xFF2A3470),
    near: Color(0xFF1A2354),
    foreground: Color(0xFFFFFFFF),
    foregroundMuted: Color(0xFFDCE7FF),
    stars: true,
  );

  /// Current conditions during the day.
  static const day = SkyPalette(
    sky: [Color(0xFF2A64A8), Color(0xFF225393), Color(0xFF1A4079)],
    skyStops: [0, 0.6, 1],
    far: Color(0xFF4F83C4),
    mid: Color(0xFF3C6CAE),
    near: Color(0xFF2A5190),
    foreground: Color(0xFFFFFFFF),
    foregroundMuted: Color(0xFFE3ECFF),
  );
}

/// A sky gradient with stars and layered mountains behind [child]. Drawn with
/// a painter, so it costs no assets and scales to any size.
class SkyScene extends StatelessWidget {
  const SkyScene({
    required this.palette,
    this.child,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final SkyPalette palette;
  final Widget? child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: palette.sky,
                  stops: palette.skyStops,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _SceneryPainter(palette)),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

typedef _Ridge = List<(double, double)>;

const _farRidge = <(double, double)>[
  (0, 0.74),
  (0.16, 0.62),
  (0.32, 0.72),
  (0.54, 0.58),
  (0.76, 0.70),
  (1, 0.63),
];
const _midRidge = <(double, double)>[
  (0, 0.84),
  (0.24, 0.74),
  (0.46, 0.86),
  (0.7, 0.73),
  (1, 0.83),
];
const _nearRidge = <(double, double)>[
  (0, 0.93),
  (0.3, 0.87),
  (0.62, 0.94),
  (1, 0.89),
];

// Fixed positions: deterministic, so repaints never make the sky twinkle.
const _stars = <(double, double, double)>[
  (0.08, 0.06, 1.4),
  (0.18, 0.16, 1.0),
  (0.27, 0.05, 1.2),
  (0.41, 0.12, 1.0),
  (0.55, 0.04, 1.4),
  (0.63, 0.15, 1.0),
  (0.74, 0.07, 1.2),
  (0.86, 0.18, 1.0),
  (0.93, 0.05, 1.4),
  (0.35, 0.24, 0.9),
  (0.7, 0.27, 0.9),
];

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter(this.palette);

  final SkyPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (palette.stars) {
      final paint = Paint()..color = const Color(0xCCFFFFFF);
      for (final (x, y, r) in _stars) {
        canvas.drawCircle(Offset(w * x, h * y), r, paint);
      }
    }

    final glow = palette.horizonGlow;
    if (glow != null) {
      final center = Offset(w * 0.5, h * 0.58);
      final radius = w * 0.45;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [glow, glow.withAlpha(0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    final sun = palette.sun;
    if (sun != null) {
      canvas.drawCircle(
        Offset(w * 0.5, h * 0.55),
        (w * 0.06).clamp(14, 36),
        Paint()..color = sun,
      );
    }

    _ridge(canvas, size, _farRidge, palette.far);
    _ridge(canvas, size, _midRidge, palette.mid);
    _ridge(canvas, size, _nearRidge, palette.near);
  }

  void _ridge(Canvas canvas, Size size, _Ridge points, Color color) {
    final path = Path()..moveTo(0, size.height);
    Offset at((double, double) p) =>
        Offset(p.$1 * size.width, p.$2 * size.height);

    path.lineTo(at(points.first).dx, at(points.first).dy);
    for (var i = 0; i < points.length - 1; i++) {
      final control = at(points[i]);
      final next = at(points[i + 1]);
      path.quadraticBezierTo(
        control.dx,
        control.dy,
        (control.dx + next.dx) / 2,
        (control.dy + next.dy) / 2,
      );
    }
    final last = at(points.last);
    path
      ..lineTo(last.dx, last.dy)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
