import 'package:atmos_weather/features/weather/data/coordinates.dart';

enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  freezingDrizzle,
  rain,
  freezingRain,
  snow,
  snowGrains,
  rainShowers,
  snowShowers,
  thunderstorm,
  thunderstormWithHail,
  unknown;

  /// Maps a WMO weather interpretation code, as documented by Open-Meteo.
  /// Codes outside the documented set become [unknown] rather than failing.
  static WeatherCondition fromWmoCode(int code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    56 || 57 => freezingDrizzle,
    61 || 63 || 65 => rain,
    66 || 67 => freezingRain,
    71 || 73 || 75 => snow,
    77 => snowGrains,
    80 || 81 || 82 => rainShowers,
    85 || 86 => snowShowers,
    95 => thunderstorm,
    96 || 99 => thunderstormWithHail,
    _ => unknown,
  };
}

class Weather {
  const Weather({
    required this.location,
    required this.temperatureC,
    required this.apparentTemperatureC,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.condition,
    required this.isDay,
    required this.observedAt,
    required this.fetchedAt,
  });

  /// The (rounded) coordinates the data is for.
  final Coordinates location;
  final double temperatureC;
  final double apparentTemperatureC;
  final int humidityPercent;
  final double windSpeedKmh;
  final WeatherCondition condition;
  final bool isDay;

  /// When the provider's model data is valid for (UTC).
  final DateTime observedAt;

  /// When this app received it (UTC). Not the same as [observedAt].
  final DateTime fetchedAt;
}
