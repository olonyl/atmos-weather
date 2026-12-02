import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/location_service.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_state.dart';
import 'package:flutter/foundation.dart';

/// Lives and dies with a signed-in session: it is created when the weather
/// page appears and disposed when it goes away (logout or expiry), so a late
/// response can never reach another session.
class WeatherViewModel extends ChangeNotifier {
  WeatherViewModel({
    required this._locationService,
    required this._repository,
    required this._isSessionValid,
  });

  final LocationService _locationService;
  final WeatherRepository _repository;
  final bool Function() _isSessionValid;

  WeatherState _state = const WeatherIdle();
  Coordinates? _coordinates;
  bool _loading = false;
  bool _disposed = false;

  WeatherState get state => _state;

  /// Locates the user the first time, then reuses the known location. Safe to
  /// call repeatedly: calls made while a load is running are ignored. Cached
  /// weather is reused while fresh unless [forceRefresh] is set.
  Future<void> load({bool forceRefresh = false}) async {
    if (_loading || !_isSessionValid()) return;
    _loading = true;
    try {
      var coordinates = _coordinates;
      if (coordinates == null) {
        _setState(const WeatherLoading(LoadStage.locating));
        coordinates = await _locationService.currentLocation();
        // Prompting can take a while; the session may have ended meanwhile.
        if (_disposed || !_isSessionValid()) return;
        _coordinates = coordinates;
      }

      final current = _state;
      _setState(
        current is WeatherLoaded
            ? WeatherLoaded(current.weather, isRefreshing: true)
            : const WeatherLoading(LoadStage.fetching),
      );
      final weather = await _repository.currentWeather(
        coordinates,
        forceRefresh: forceRefresh,
      );
      _setState(WeatherLoaded(weather));
    } on WeatherException catch (e) {
      _setState(WeatherFailed(e.problem));
    } on Exception {
      _setState(const WeatherFailed(WeatherProblem.unknown));
    } finally {
      _loading = false;
    }
  }

  /// Foreground policy: when the user comes back, reload. The repository's TTL
  /// decides whether that costs a request, so there is no polling.
  Future<void> refreshIfStale() async {
    if (_state is WeatherLoaded) await load();
  }

  void _setState(WeatherState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
