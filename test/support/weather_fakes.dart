import 'dart:async';

import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/location_service.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_service.dart';

const mexicoCity = Coordinates(latitude: 19.4326, longitude: -99.1332);

Weather sampleWeather({
  Coordinates location = const Coordinates(latitude: 19.43, longitude: -99.13),
  double temperatureC = 20.7,
  WeatherCondition condition = WeatherCondition.overcast,
  bool isDay = true,
  DateTime? fetchedAt,
}) => Weather(
  location: location,
  temperatureC: temperatureC,
  apparentTemperatureC: 20.1,
  humidityPercent: 48,
  windSpeedKmh: 3.6,
  condition: condition,
  isDay: isDay,
  observedAt: DateTime.utc(2026, 12, 2, 21, 15),
  fetchedAt: fetchedAt ?? DateTime.utc(2026, 12, 2, 21, 16),
);

class FakeLocationService implements LocationService {
  Coordinates coordinates = mexicoCity;

  /// Thrown by the next call when set.
  Object? error;

  /// When set, calls wait for it, simulating a pending permission prompt.
  Completer<void>? gate;

  int calls = 0;

  @override
  Future<Coordinates> currentLocation() async {
    calls++;
    await gate?.future;
    final failure = error;
    if (failure != null) throw failure;
    return coordinates;
  }
}

class FakeWeatherService implements WeatherService {
  FakeWeatherService(this._clock);

  /// Stamps `fetchedAt` like the real service does.
  final Clock _clock;

  Object? error;
  Completer<void>? gate;
  double temperatureC = 20.7;
  WeatherCondition condition = WeatherCondition.overcast;
  bool isDay = true;
  final requested = <Coordinates>[];

  @override
  Future<Weather> fetchCurrent(Coordinates coordinates) async {
    requested.add(coordinates);
    await gate?.future;
    final failure = error;
    if (failure != null) throw failure;
    return sampleWeather(
      location: coordinates,
      temperatureC: temperatureC,
      condition: condition,
      isDay: isDay,
      fetchedAt: _clock().toUtc(),
    );
  }
}
