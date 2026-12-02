import 'dart:async';

import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_clock.dart';
import '../../../support/weather_fakes.dart';

const _here = Coordinates(latitude: 19.43, longitude: -99.13);

void main() {
  late FakeClock clock;
  late FakeWeatherService service;
  late WeatherRepository repository;

  setUp(() {
    clock = FakeClock();
    service = FakeWeatherService(clock.call);
    repository = WeatherRepository(service: service, clock: clock.call);
  });

  test('sends only rounded coordinates to the provider', () async {
    await repository.currentWeather(
      const Coordinates(latitude: 19.43259, longitude: -99.13326),
    );

    expect(service.requested, [_here]);
  });

  group('freshness', () {
    test('reuses a fresh entry', () async {
      final first = await repository.currentWeather(_here);
      clock.advance(const Duration(minutes: 5));
      final second = await repository.currentWeather(_here);

      expect(service.requested, hasLength(1));
      expect(second, same(first));
    });

    test('expires exactly at the ttl, not before', () async {
      await repository.currentWeather(_here);

      clock.advance(WeatherRepository.defaultTtl - const Duration(seconds: 1));
      await repository.currentWeather(_here);
      expect(service.requested, hasLength(1));

      clock.advance(const Duration(seconds: 1));
      await repository.currentWeather(_here);
      expect(service.requested, hasLength(2));
    });

    test('honours a custom ttl', () async {
      repository = WeatherRepository(
        service: service,
        clock: clock.call,
        ttl: const Duration(minutes: 1),
      );
      await repository.currentWeather(_here);

      clock.advance(const Duration(minutes: 1));
      await repository.currentWeather(_here);

      expect(service.requested, hasLength(2));
    });

    test('does not trust an entry stamped in the future', () async {
      await repository.currentWeather(_here);

      clock.advance(const Duration(hours: -1));
      await repository.currentWeather(_here);

      expect(service.requested, hasLength(2));
    });
  });

  group('forceRefresh', () {
    test('bypasses a fresh entry and replaces it', () async {
      await repository.currentWeather(_here);
      service.temperatureC = 30;

      final forced = await repository.currentWeather(_here, forceRefresh: true);
      final afterwards = await repository.currentWeather(_here);

      expect(service.requested, hasLength(2));
      expect(forced.temperatureC, 30);
      expect(afterwards, same(forced));
    });
  });

  group('cache key', () {
    test('nearby positions share an entry', () async {
      await repository.currentWeather(
        const Coordinates(latitude: 19.4321, longitude: -99.1331),
      );
      await repository.currentWeather(
        const Coordinates(latitude: 19.4349, longitude: -99.1349),
      );

      expect(service.requested, hasLength(1));
    });

    test('a different location never gets another location\'s data', () async {
      await repository.currentWeather(_here);
      final other = await repository.currentWeather(
        const Coordinates(latitude: 40.42, longitude: -3.7),
      );

      expect(service.requested, hasLength(2));
      expect(other.location.latitude, 40.42);
    });
  });

  group('concurrent requests', () {
    test('share a single network call', () async {
      service.gate = Completer<void>();

      final a = repository.currentWeather(_here);
      final b = repository.currentWeather(_here);
      service.gate!.complete();
      final results = await Future.wait([a, b]);

      expect(service.requested, hasLength(1));
      expect(results[0], same(results[1]));
    });

    test('a forced refresh joins one that is already running', () async {
      service.gate = Completer<void>();

      final a = repository.currentWeather(_here);
      final b = repository.currentWeather(_here, forceRefresh: true);
      service.gate!.complete();
      await Future.wait([a, b]);

      expect(service.requested, hasLength(1));
    });
  });

  group('failures', () {
    test('are not cached and do not block the next attempt', () async {
      service.error = const WeatherException(WeatherProblem.network);
      await expectLater(
        repository.currentWeather(_here),
        throwsA(isA<WeatherException>()),
      );

      service.error = null;
      final weather = await repository.currentWeather(_here);

      expect(weather.temperatureC, 20.7);
      expect(service.requested, hasLength(2));
    });

    test('are delivered to everyone sharing the request', () async {
      service
        ..gate = Completer<void>()
        ..error = const WeatherException(WeatherProblem.timeout);

      final a = expectLater(
        repository.currentWeather(_here),
        throwsA(isA<WeatherException>()),
      );
      final b = expectLater(
        repository.currentWeather(_here),
        throwsA(isA<WeatherException>()),
      );
      service.gate!.complete();
      await Future.wait([a, b]);

      expect(service.requested, hasLength(1));
    });
  });
}
