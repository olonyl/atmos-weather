import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/ui/weather_presentation.dart';
import 'package:material_ui/material_ui.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({required this.weather, super.key});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = weather.condition;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Near ${weather.location.latitude}, ${weather.location.longitude}',
          style: theme.textTheme.labelLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Semantics(
          label:
              '${weather.temperatureC.round()} degrees Celsius, '
              '${condition.label}',
          excludeSemantics: true,
          child: Column(
            children: [
              Icon(
                condition.icon(isDay: weather.isDay),
                size: 72,
                color: theme.colorScheme.primary,
              ),
              Text(
                '${weather.temperatureC.round()}°C',
                style: theme.textTheme.displayMedium,
              ),
              Text(condition.label, style: theme.textTheme.titleLarge),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              _DetailRow(
                label: 'Feels like',
                value: '${weather.apparentTemperatureC.round()}°C',
              ),
              _DetailRow(
                label: 'Humidity',
                value: '${weather.humidityPercent}%',
              ),
              _DetailRow(
                label: 'Wind',
                value: '${weather.windSpeedKmh.round()} km/h',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Model data for ${_clock(weather.observedAt)} · '
          'received ${_clock(weather.fetchedAt)}',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Weather data by Open-Meteo.com (CC BY 4.0)',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  static String _clock(DateTime utc) {
    final local = utc.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
