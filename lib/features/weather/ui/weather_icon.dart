import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:material_ui/material_ui.dart';

/// One glyph in a composed weather icon.
class WeatherIconLayer {
  const WeatherIconLayer(
    this.icon,
    this.color, {
    this.scale = 1,
    this.alignment = Alignment.center,
  });

  final IconData icon;
  final Color color;

  /// Fraction of the icon's size.
  final double scale;
  final Alignment alignment;
}

/// The glyphs that depict [condition], by day or night. The Material set has
/// no "partly cloudy" or "rain" glyph, so those are composed from sun/moon,
/// cloud and drop/flake/bolt layers.
List<WeatherIconLayer> weatherIconLayers(
  WeatherCondition condition, {
  required bool isDay,
}) {
  const cloudHigh = WeatherIconLayer(
    Icons.cloud,
    AtmosColors.cloud,
    scale: 0.74,
    alignment: Alignment(0, -0.62),
  );
  const drop = Icons.water_drop;
  const flake = Icons.ac_unit;

  final body = isDay
      ? const WeatherIconLayer(Icons.sunny, AtmosColors.sun)
      : const WeatherIconLayer(Icons.nightlight_round, AtmosColors.moon);

  WeatherIconLayer at(
    IconData icon,
    Color color,
    double x, {
    double scale = 0.27,
  }) => WeatherIconLayer(icon, color, scale: scale, alignment: Alignment(x, 1));

  return switch (condition) {
    WeatherCondition.clear || WeatherCondition.mainlyClear => [body],
    WeatherCondition.partlyCloudy => [
      WeatherIconLayer(
        body.icon,
        body.color,
        scale: 0.62,
        alignment: Alignment.topRight,
      ),
      const WeatherIconLayer(
        Icons.cloud,
        AtmosColors.cloud,
        scale: 0.82,
        alignment: Alignment.bottomLeft,
      ),
    ],
    WeatherCondition.overcast => const [
      WeatherIconLayer(Icons.cloud, AtmosColors.cloud),
    ],
    WeatherCondition.fog => const [
      WeatherIconLayer(Icons.foggy, AtmosColors.cloud),
    ],
    WeatherCondition.drizzle => [cloudHigh, at(drop, AtmosColors.rain, 0)],
    WeatherCondition.rain => [
      cloudHigh,
      at(drop, AtmosColors.rain, -0.3),
      at(drop, AtmosColors.rain, 0.3),
    ],
    WeatherCondition.rainShowers => [
      cloudHigh,
      at(drop, AtmosColors.rain, -0.5),
      at(drop, AtmosColors.rain, 0),
      at(drop, AtmosColors.rain, 0.5),
    ],
    WeatherCondition.freezingDrizzle => [
      cloudHigh,
      at(flake, AtmosColors.snow, 0),
    ],
    WeatherCondition.freezingRain => [
      cloudHigh,
      at(drop, AtmosColors.rain, -0.3),
      at(flake, AtmosColors.snow, 0.3),
    ],
    WeatherCondition.snow => [
      cloudHigh,
      at(flake, AtmosColors.snow, -0.3),
      at(flake, AtmosColors.snow, 0.3),
    ],
    WeatherCondition.snowShowers => [
      cloudHigh,
      at(flake, AtmosColors.snow, -0.5),
      at(flake, AtmosColors.snow, 0),
      at(flake, AtmosColors.snow, 0.5),
    ],
    WeatherCondition.snowGrains => [
      cloudHigh,
      at(Icons.grain, AtmosColors.snow, 0),
    ],
    WeatherCondition.thunderstorm => [
      cloudHigh,
      at(Icons.bolt, AtmosColors.bolt, 0, scale: 0.5),
    ],
    WeatherCondition.thunderstormWithHail => [
      cloudHigh,
      at(Icons.bolt, AtmosColors.bolt, -0.25, scale: 0.5),
      at(Icons.grain, AtmosColors.snow, 0.45),
    ],
    WeatherCondition.unknown => const [
      WeatherIconLayer(Icons.cloud_queue, AtmosColors.onSurfaceMuted),
    ],
  };
}

/// A weather glyph that follows the WMO code and day/night. Decorative: the
/// condition is also written out, so it is hidden from screen readers.
class WeatherIcon extends StatelessWidget {
  const WeatherIcon({
    required this.condition,
    required this.isDay,
    this.size = 96,
    super.key,
  });

  final WeatherCondition condition;
  final bool isDay;
  final double size;

  @override
  Widget build(BuildContext context) {
    final layers = weatherIconLayers(condition, isDay: isDay);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            for (final layer in layers)
              Align(
                alignment: layer.alignment,
                child: Icon(
                  layer.icon,
                  size: size * layer.scale,
                  color: layer.color,
                  shadows: [
                    Shadow(
                      color: layer.color.withAlpha(90),
                      blurRadius: size * 0.18,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
