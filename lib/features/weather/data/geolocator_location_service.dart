import 'dart:async';

import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/location_service.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:geolocator/geolocator.dart';

/// Browser geolocation through `geolocator`.
///
/// It deliberately calls [Geolocator.getCurrentPosition] directly instead of
/// checkPermission/requestPermission: on web the latter reports
/// "denied forever" for any failure (timeouts included) and the Permissions
/// API is not available in every browser. The browser prompt is triggered by
/// the position request itself, and failures are told apart by exception type.
class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService({this.timeout = const Duration(seconds: 15)});

  /// Applied in Dart because the plugin's web `timeLimit` is not reliable.
  final Duration timeout;

  @override
  Future<Coordinates> currentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        // Low accuracy is enough for weather and is faster and less invasive.
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(timeout);

      final coordinates = Coordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!coordinates.isValid) {
        throw const WeatherException(WeatherProblem.locationUnavailable);
      }
      return coordinates;
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw const WeatherException(WeatherProblem.locationTimeout);
    } on PermissionDeniedException {
      throw const WeatherException(WeatherProblem.permissionDenied);
    } on Exception {
      throw const WeatherException(WeatherProblem.locationUnavailable);
    }
  }
}
