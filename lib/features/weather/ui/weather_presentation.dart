import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:material_ui/material_ui.dart';

extension WeatherConditionPresentation on WeatherCondition {
  String get label => switch (this) {
    WeatherCondition.clear => 'Clear sky',
    WeatherCondition.mainlyClear => 'Mainly clear',
    WeatherCondition.partlyCloudy => 'Partly cloudy',
    WeatherCondition.overcast => 'Overcast',
    WeatherCondition.fog => 'Fog',
    WeatherCondition.drizzle => 'Drizzle',
    WeatherCondition.freezingDrizzle => 'Freezing drizzle',
    WeatherCondition.rain => 'Rain',
    WeatherCondition.freezingRain => 'Freezing rain',
    WeatherCondition.snow => 'Snow',
    WeatherCondition.snowGrains => 'Snow grains',
    WeatherCondition.rainShowers => 'Rain showers',
    WeatherCondition.snowShowers => 'Snow showers',
    WeatherCondition.thunderstorm => 'Thunderstorm',
    WeatherCondition.thunderstormWithHail => 'Thunderstorm with hail',
    WeatherCondition.unknown => 'Unknown conditions',
  };

  IconData icon({required bool isDay}) => switch (this) {
    WeatherCondition.clear || WeatherCondition.mainlyClear =>
      isDay ? Icons.wb_sunny : Icons.nightlight_round,
    WeatherCondition.partlyCloudy => Icons.wb_cloudy,
    WeatherCondition.overcast => Icons.cloud,
    WeatherCondition.fog => Icons.foggy,
    WeatherCondition.drizzle ||
    WeatherCondition.freezingDrizzle ||
    WeatherCondition.rain ||
    WeatherCondition.freezingRain ||
    WeatherCondition.rainShowers => Icons.grain,
    WeatherCondition.snow ||
    WeatherCondition.snowGrains ||
    WeatherCondition.snowShowers => Icons.ac_unit,
    WeatherCondition.thunderstorm ||
    WeatherCondition.thunderstormWithHail => Icons.thunderstorm,
    WeatherCondition.unknown => Icons.help_outline,
  };
}

extension WeatherProblemPresentation on WeatherProblem {
  String get title => switch (this) {
    WeatherProblem.permissionDenied => 'Location access was denied.',
    WeatherProblem.locationUnavailable =>
      'Your location is not available right now.',
    WeatherProblem.locationTimeout => 'Finding your location took too long.',
    WeatherProblem.network => 'Could not reach the weather service.',
    WeatherProblem.timeout => 'The weather service took too long to respond.',
    WeatherProblem.rateLimited => 'Too many requests to the weather service.',
    WeatherProblem.server => 'The weather service had a problem.',
    WeatherProblem.badData =>
      'The weather service returned data that could not be read.',
    WeatherProblem.unknown => 'Something went wrong.',
  };

  String get hint => switch (this) {
    WeatherProblem.permissionDenied =>
      'Allow location access for this site in your browser settings, '
          'then try again.',
    WeatherProblem.locationUnavailable =>
      'Check that location is enabled on your device, then try again.',
    WeatherProblem.locationTimeout => 'Try again in a moment.',
    WeatherProblem.network => 'Check your connection and try again.',
    WeatherProblem.rateLimited => 'Wait a minute and try again.',
    WeatherProblem.timeout ||
    WeatherProblem.server ||
    WeatherProblem.badData ||
    WeatherProblem.unknown => 'Try again in a moment.',
  };
}
