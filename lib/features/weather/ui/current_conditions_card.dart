import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/breakpoints.dart';
import 'package:atmos_weather/core/ui/sky_scene.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/ui/weather_formatters.dart';
import 'package:atmos_weather/features/weather/ui/weather_icon.dart';
import 'package:atmos_weather/features/weather/ui/weather_presentation.dart';
import 'package:material_ui/material_ui.dart';

/// The headline panel: where, how warm, what it looks like, and how recent the
/// data is. The sky follows day/night and the icon follows the WMO code.
class CurrentConditionsCard extends StatelessWidget {
  const CurrentConditionsCard({required this.weather, super.key});

  final Weather weather;

  /// The place name, when there is one. Coordinates are not reverse-geocoded
  /// (that would send them to yet another provider), so this is generic.
  static const locationLabel = 'Current location';

  @override
  Widget build(BuildContext context) {
    final palette = weather.isDay ? SkyPalette.day : SkyPalette.night;
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final text = Theme.of(context).textTheme;
    final temperature = weather.temperatureC.round();
    final feelsLike = weather.apparentTemperatureC.round();
    final condition = weather.condition.label;

    final muted = TextStyle(color: palette.foregroundMuted);

    return SkyScene(
      palette: palette,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 28,
          compact ? 20 : 28,
          compact ? 20 : 28,
          compact ? 20 : 24,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: palette.foreground),
          child: IconTheme(
            data: IconThemeData(color: palette.foreground),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.location_on,
                        color: AtmosColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(locationLabel, style: text.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            '${formatLongDate(weather.fetchedAt)} · '
                            '${weather.location.latitude}, '
                            '${weather.location.longitude}',
                            style: text.bodyMedium?.merge(muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 20 : 36),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        label:
                            '$temperature degrees Celsius, $condition, '
                            'feels like $feelsLike degrees',
                        excludeSemantics: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$temperature°C',
                                style: text.displayLarge?.copyWith(
                                  fontSize: compact ? 64 : 88,
                                  height: 1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              condition,
                              style: compact
                                  ? text.titleLarge
                                  : text.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Feels like $feelsLike°C',
                              style: text.bodyLarge?.merge(muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    WeatherIcon(
                      condition: weather.condition,
                      isDay: weather.isDay,
                      size: compact ? 72 : 132,
                    ),
                  ],
                ),
                SizedBox(height: compact ? 56 : 84),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.circle,
                            size: 8,
                            color: AtmosColors.ok,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Updated ${formatClockTime(weather.fetchedAt)}',
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Model data for ${formatClockTime(weather.observedAt)}',
                      style: text.bodySmall?.merge(muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
