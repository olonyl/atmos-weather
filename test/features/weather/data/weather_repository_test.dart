import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/weather_fakes.dart';

void main() {
  test('sends only rounded coordinates to the provider', () async {
    final service = FakeWeatherService();
    final repository = WeatherRepository(service: service);

    await repository.currentWeather(
      const Coordinates(latitude: 19.43259, longitude: -99.13326),
    );

    expect(service.requested, [
      const Coordinates(latitude: 19.43, longitude: -99.13),
    ]);
  });
}
