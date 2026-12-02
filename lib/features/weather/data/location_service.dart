import 'package:atmos_weather/features/weather/data/coordinates.dart';

abstract interface class LocationService {
  /// Resolves the device's approximate location, asking for permission if the
  /// platform requires it. Throws a `WeatherException`.
  Future<Coordinates> currentLocation();
}
