import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';

abstract interface class WeatherService {
  /// Throws a `WeatherException`.
  Future<Weather> fetchCurrent(Coordinates coordinates);
}
