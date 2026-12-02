import 'dart:async';

import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/open_meteo_weather_service.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../support/fake_clock.dart';

// Captured from the live API; `time` has no offset because of timezone=GMT.
const _payload = '''
{"latitude":19.437609,"longitude":-99.10715,"utc_offset_seconds":0,
"timezone":"GMT","current_units":{"temperature_2m":"°C","wind_speed_10m":"km/h"},
"current":{"time":"2026-12-02T21:15","interval":900,"temperature_2m":20.7,
"relative_humidity_2m":48,"apparent_temperature":20.1,"weather_code":3,
"wind_speed_10m":3.6,"is_day":1}}
''';

const _location = Coordinates(latitude: 19.43, longitude: -99.13);

void main() {
  late FakeClock clock;

  setUp(() => clock = FakeClock(DateTime.utc(2026, 12, 2, 21, 20)));

  OpenMeteoWeatherService serviceFor(
    Future<http.Response> Function(http.Request) handler, {
    Duration timeout = const Duration(seconds: 10),
  }) => OpenMeteoWeatherService(
    client: MockClient(handler),
    clock: clock.call,
    timeout: timeout,
  );

  Future<void> expectProblem(
    OpenMeteoWeatherService service,
    WeatherProblem problem,
  ) => expectLater(
    service.fetchCurrent(_location),
    throwsA(
      isA<WeatherException>().having((e) => e.problem, 'problem', problem),
    ),
  );

  test('parses a response and sends explicit units and GMT', () async {
    late Uri requested;
    final service = serviceFor((request) async {
      requested = request.url;
      return http.Response(_payload, 200);
    });

    final weather = await service.fetchCurrent(_location);

    expect(weather.temperatureC, 20.7);
    expect(weather.apparentTemperatureC, 20.1);
    expect(weather.humidityPercent, 48);
    expect(weather.windSpeedKmh, 3.6);
    expect(weather.condition, WeatherCondition.overcast);
    expect(weather.isDay, isTrue);
    expect(weather.location, _location);

    expect(requested.host, 'api.open-meteo.com');
    expect(requested.queryParameters['latitude'], '19.43');
    expect(requested.queryParameters['longitude'], '-99.13');
    expect(requested.queryParameters['timezone'], 'GMT');
    expect(requested.queryParameters['temperature_unit'], 'celsius');
    expect(requested.queryParameters['wind_speed_unit'], 'kmh');
  });

  test(
    'reads the provider time as UTC and keeps fetch time separate',
    () async {
      final weather = await serviceFor(
        (_) async => http.Response(_payload, 200),
      ).fetchCurrent(_location);

      expect(weather.observedAt, DateTime.utc(2026, 12, 2, 21, 15));
      expect(weather.observedAt.isUtc, isTrue);
      expect(weather.fetchedAt, DateTime.utc(2026, 12, 2, 21, 20));
    },
  );

  test('honours an explicit offset in the time', () async {
    final body = _payload.replaceFirst(
      '2026-12-02T21:15',
      '2026-12-02T15:15-06:00',
    );

    final weather = await serviceFor((_) async => http.Response(body, 200))
        .fetchCurrent(_location);

    expect(weather.observedAt, DateTime.utc(2026, 12, 2, 21, 15));
  });

  test('accepts whole numbers where doubles are expected', () async {
    final body = _payload
        .replaceFirst('"temperature_2m":20.7', '"temperature_2m":21')
        .replaceFirst('"wind_speed_10m":3.6', '"wind_speed_10m":4');

    final weather = await serviceFor((_) async => http.Response(body, 200))
        .fetchCurrent(_location);

    expect(weather.temperatureC, 21.0);
    expect(weather.windSpeedKmh, 4.0);
  });

  test('maps an unknown weather code to unknown instead of failing', () async {
    final body = _payload.replaceFirst('"weather_code":3', '"weather_code":42');

    final weather = await serviceFor((_) async => http.Response(body, 200))
        .fetchCurrent(_location);

    expect(weather.condition, WeatherCondition.unknown);
  });

  group('failures', () {
    test('429 is rateLimited', () {
      return expectProblem(
        serviceFor((_) async => http.Response('', 429)),
        WeatherProblem.rateLimited,
      );
    });

    test('5xx and other non-200 are server problems', () async {
      await expectProblem(
        serviceFor((_) async => http.Response('', 503)),
        WeatherProblem.server,
      );
      await expectProblem(
        serviceFor((_) async => http.Response('', 400)),
        WeatherProblem.server,
      );
    });

    test('transport errors are network problems', () {
      return expectProblem(
        serviceFor((_) async => throw http.ClientException('offline')),
        WeatherProblem.network,
      );
    });

    test('a request that never answers times out', () {
      return expectProblem(
        serviceFor(
          (_) => Completer<http.Response>().future,
          timeout: const Duration(milliseconds: 20),
        ),
        WeatherProblem.timeout,
      );
    });

    for (final (name, body) in [
      ('not JSON', 'oops'),
      ('not an object', '[]'),
      ('no current block', '{"latitude":1}'),
      (
        'missing field',
        _payload.replaceFirst('"relative_humidity_2m":48,', ''),
      ),
      (
        'wrong type',
        _payload.replaceFirst(
          '"wind_speed_10m":3.6',
          '"wind_speed_10m":"fast"',
        ),
      ),
      ('null value', _payload.replaceFirst('"is_day":1', '"is_day":null')),
      ('missing time', _payload.replaceFirst('"time":"2026-12-02T21:15",', '')),
      ('garbled time', _payload.replaceFirst('2026-12-02T21:15', 'yesterday')),
    ]) {
      test('malformed payload ($name) is badData', () {
        return expectProblem(
          serviceFor((_) async => http.Response(body, 200)),
          WeatherProblem.badData,
        );
      });
    }
  });

  group('WMO codes', () {
    test('covers the documented groups', () {
      expect(WeatherCondition.fromWmoCode(0), WeatherCondition.clear);
      expect(WeatherCondition.fromWmoCode(48), WeatherCondition.fog);
      expect(
        WeatherCondition.fromWmoCode(57),
        WeatherCondition.freezingDrizzle,
      );
      expect(WeatherCondition.fromWmoCode(65), WeatherCondition.rain);
      expect(WeatherCondition.fromWmoCode(77), WeatherCondition.snowGrains);
      expect(WeatherCondition.fromWmoCode(82), WeatherCondition.rainShowers);
      expect(WeatherCondition.fromWmoCode(95), WeatherCondition.thunderstorm);
      expect(
        WeatherCondition.fromWmoCode(99),
        WeatherCondition.thunderstormWithHail,
      );
      expect(WeatherCondition.fromWmoCode(-1), WeatherCondition.unknown);
    });
  });
}
