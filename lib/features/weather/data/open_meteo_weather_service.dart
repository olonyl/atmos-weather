import 'dart:async';
import 'dart:convert';

import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_service.dart';
import 'package:http/http.dart' as http;

/// Current conditions from Open-Meteo (https://open-meteo.com), which needs no
/// API key and allows cross-origin browser requests. Data is CC BY 4.0 and
/// model-based, not a station measurement.
class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService({
    required this._client,
    required this._clock,
    this.timeout = const Duration(seconds: 10),
  });

  static const _currentVariables =
      'temperature_2m,relative_humidity_2m,apparent_temperature,'
      'weather_code,wind_speed_10m,is_day';

  final http.Client _client;
  final Clock _clock;
  final Duration timeout;

  @override
  Future<Weather> fetchCurrent(Coordinates coordinates) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': coordinates.latitude.toString(),
      'longitude': coordinates.longitude.toString(),
      'current': _currentVariables,
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
      // GMT makes the timestamps UTC, so they do not depend on the browser.
      'timezone': 'GMT',
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const WeatherException(WeatherProblem.timeout);
    } on http.ClientException {
      // Offline, DNS, CORS and blocked requests are indistinguishable in a
      // browser, so they share one problem.
      throw const WeatherException(WeatherProblem.network);
    }

    if (response.statusCode == 429) {
      throw const WeatherException(WeatherProblem.rateLimited);
    }
    if (response.statusCode != 200) {
      throw const WeatherException(WeatherProblem.server);
    }

    try {
      return _parse(response.body, coordinates);
    } on FormatException {
      throw const WeatherException(WeatherProblem.badData);
    }
  }

  Weather _parse(String body, Coordinates coordinates) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Unexpected response shape');
    }
    final current = decoded['current'];
    if (current is! Map<String, Object?>) {
      throw const FormatException('Missing "current"');
    }

    return Weather(
      location: coordinates,
      temperatureC: _number(current, 'temperature_2m'),
      apparentTemperatureC: _number(current, 'apparent_temperature'),
      humidityPercent: _number(current, 'relative_humidity_2m').round(),
      windSpeedKmh: _number(current, 'wind_speed_10m'),
      condition: WeatherCondition.fromWmoCode(
        _number(current, 'weather_code').round(),
      ),
      isDay: _number(current, 'is_day') == 1,
      observedAt: _parseUtc(current['time']),
      fetchedAt: _clock().toUtc(),
    );
  }

  /// JSON numbers arrive as int or double depending on the value.
  static double _number(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is num && value.isFinite) return value.toDouble();
    throw FormatException('Missing or invalid "$key"');
  }

  /// With `timezone=GMT` the API returns e.g. "2026-12-02T21:15" without an
  /// offset; Dart would read that as local time, so UTC is made explicit.
  static DateTime _parseUtc(Object? value) {
    if (value is! String) throw const FormatException('Missing "time"');
    final hasOffset = RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value);
    return DateTime.parse(hasOffset ? value : '${value}Z').toUtc();
  }
}
