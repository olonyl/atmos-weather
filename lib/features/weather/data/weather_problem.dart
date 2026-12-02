/// Everything that can go wrong while locating the user or fetching weather,
/// as the UI needs to tell them apart.
enum WeatherProblem {
  permissionDenied,
  locationUnavailable,
  locationTimeout,
  network,
  timeout,
  rateLimited,
  server,
  badData,
  unknown,
}

class WeatherException implements Exception {
  const WeatherException(this.problem);

  final WeatherProblem problem;

  @override
  String toString() => 'WeatherException($problem)';
}
