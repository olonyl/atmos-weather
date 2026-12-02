import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';

enum LoadStage { locating, fetching }

sealed class WeatherState {
  const WeatherState();
}

final class WeatherIdle extends WeatherState {
  const WeatherIdle();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading(this.stage);

  final LoadStage stage;
}

final class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.weather, {this.isRefreshing = false});

  final Weather weather;
  final bool isRefreshing;
}

final class WeatherFailed extends WeatherState {
  const WeatherFailed(this.problem);

  final WeatherProblem problem;
}
