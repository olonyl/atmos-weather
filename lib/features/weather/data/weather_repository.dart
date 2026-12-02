import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_service.dart';

/// Single place the UI gets weather from. It owns the data policy:
///
/// * only rounded coordinates are sent to the provider;
/// * results are reused for [ttl] per rounded location (cache-aside, in memory
///   only, never persisted);
/// * concurrent requests for the same location share one network call.
///
/// An instance is created per signed-in session, so its cache cannot outlive a
/// logout.
class WeatherRepository {
  WeatherRepository({
    required this._service,
    required this._clock,
    this.ttl = defaultTtl,
  });

  /// Below the provider's 15-minute model interval, so waiting this long
  /// rarely costs any freshness.
  static const defaultTtl = Duration(minutes: 10);

  final WeatherService _service;
  final Clock _clock;
  final Duration ttl;

  final _cache = <Coordinates, Weather>{};
  final _inFlight = <Coordinates, Future<Weather>>{};

  /// Returns cached data while it is fresh, unless [forceRefresh] is set.
  Future<Weather> currentWeather(
    Coordinates coordinates, {
    bool forceRefresh = false,
  }) {
    final key = coordinates.rounded();
    if (!forceRefresh) {
      final cached = _cache[key];
      if (cached != null && _isFresh(cached)) return Future.value(cached);
    }
    // Also joins a forced refresh to a request that is already running.
    return _inFlight[key] ??= _fetch(key);
  }

  Future<Weather> _fetch(Coordinates key) async {
    try {
      final weather = await _service.fetchCurrent(key);
      _cache[key] = weather;
      return weather;
    } finally {
      _inFlight.removeWhere((cached, _) => cached == key);
    }
  }

  /// Expired exactly at [ttl]. A timestamp from the future (the clock went
  /// backwards) is not trusted.
  bool _isFresh(Weather weather) {
    final age = _clock().toUtc().difference(weather.fetchedAt);
    return !age.isNegative && age < ttl;
  }
}
