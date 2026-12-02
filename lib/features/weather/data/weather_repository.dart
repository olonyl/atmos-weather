import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_service.dart';

/// Single place the UI gets weather from. Owns the data policy: what is sent
/// to the provider (rounded coordinates) and, later, how long results are
/// reused.
class WeatherRepository {
  WeatherRepository({required this._service});

  final WeatherService _service;

  Future<Weather> currentWeather(Coordinates coordinates) =>
      _service.fetchCurrent(coordinates.rounded());
}
