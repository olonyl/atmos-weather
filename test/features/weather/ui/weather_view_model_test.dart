import 'dart:async';

import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_state.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_clock.dart';
import '../../../support/weather_fakes.dart';

void main() {
  late FakeClock clock;
  late FakeLocationService location;
  late FakeWeatherService service;
  late bool sessionValid;
  late WeatherViewModel viewModel;
  late List<WeatherState> states;

  WeatherRepository newRepository() =>
      WeatherRepository(service: service, clock: clock.call);

  setUp(() {
    clock = FakeClock();
    location = FakeLocationService();
    service = FakeWeatherService(clock.call);
    sessionValid = true;
    viewModel = WeatherViewModel(
      locationService: location,
      repository: newRepository(),
      isSessionValid: () => sessionValid,
    );
    states = [];
    viewModel.addListener(() => states.add(viewModel.state));
  });

  tearDown(() => viewModel.dispose());

  WeatherProblem problemOf(WeatherViewModel vm) =>
      (vm.state as WeatherFailed).problem;

  test('starts idle and asks for nothing until told to', () {
    expect(viewModel.state, isA<WeatherIdle>());
    expect(location.calls, 0);
    expect(service.requested, isEmpty);
  });

  test('locates, fetches and loads', () async {
    await viewModel.load();

    expect(states.map((s) => s.runtimeType), [
      WeatherLoading,
      WeatherLoading,
      WeatherLoaded,
    ]);
    expect((states[0] as WeatherLoading).stage, LoadStage.locating);
    expect((states[1] as WeatherLoading).stage, LoadStage.fetching);
    expect((viewModel.state as WeatherLoaded).weather.temperatureC, 20.7);
  });

  test('a denied permission is recoverable', () async {
    location.error = const WeatherException(WeatherProblem.permissionDenied);

    await viewModel.load();
    expect(problemOf(viewModel), WeatherProblem.permissionDenied);
    expect(service.requested, isEmpty);

    location.error = null;
    await viewModel.load();
    expect(viewModel.state, isA<WeatherLoaded>());
    expect(location.calls, 2);
  });

  test(
    'a provider failure keeps the location and only retries the fetch',
    () async {
      service.error = const WeatherException(WeatherProblem.network);

      await viewModel.load();
      expect(problemOf(viewModel), WeatherProblem.network);

      service.error = null;
      await viewModel.load();

      expect(viewModel.state, isA<WeatherLoaded>());
      expect(location.calls, 1);
      expect(service.requested, hasLength(2));
    },
  );

  test('unexpected exceptions surface as unknown instead of hanging', () async {
    service.error = Exception('boom');

    await viewModel.load();

    expect(problemOf(viewModel), WeatherProblem.unknown);
  });

  test('refreshing keeps showing the previous weather meanwhile', () async {
    await viewModel.load();
    states.clear();
    service.gate = Completer<void>();
    service.temperatureC = 25;

    final refresh = viewModel.load(forceRefresh: true);
    final during = viewModel.state as WeatherLoaded;
    expect(during.isRefreshing, isTrue);
    expect(during.weather.temperatureC, 20.7);

    service.gate!.complete();
    await refresh;

    final after = viewModel.state as WeatherLoaded;
    expect(after.isRefreshing, isFalse);
    expect(after.weather.temperatureC, 25);
  });

  group('caching', () {
    test('a plain load reuses fresh weather, a forced one does not', () async {
      await viewModel.load();
      await viewModel.load();
      expect(service.requested, hasLength(1));

      await viewModel.load(forceRefresh: true);
      expect(service.requested, hasLength(2));
    });

    test('coming back soon does not call the provider', () async {
      await viewModel.load();
      clock.advance(const Duration(minutes: 3));

      await viewModel.refreshIfStale();

      expect(service.requested, hasLength(1));
    });

    test('coming back after the ttl reloads', () async {
      await viewModel.load();
      service.temperatureC = 18;
      clock.advance(WeatherRepository.defaultTtl);

      await viewModel.refreshIfStale();

      expect(service.requested, hasLength(2));
      expect((viewModel.state as WeatherLoaded).weather.temperatureC, 18);
    });

    test('coming back does nothing before there is any weather', () async {
      await viewModel.refreshIfStale();
      expect(viewModel.state, isA<WeatherIdle>());
      expect(location.calls, 0);

      location.error = const WeatherException(WeatherProblem.permissionDenied);
      await viewModel.load();
      location.calls = 0;
      await viewModel.refreshIfStale();
      expect(location.calls, 0);
    });
  });

  test('calls made while loading are ignored', () async {
    location.gate = Completer<void>();

    final first = viewModel.load();
    await viewModel.load();
    await viewModel.load();
    location.gate!.complete();
    await first;

    expect(location.calls, 1);
    expect(service.requested, hasLength(1));
  });

  group('session lifetime', () {
    test('does nothing without a valid session', () async {
      sessionValid = false;

      await viewModel.load();

      expect(viewModel.state, isA<WeatherIdle>());
      expect(location.calls, 0);
    });

    test(
      'does not call the provider if the session ended during the prompt',
      () async {
        location.gate = Completer<void>();
        final load = viewModel.load();

        sessionValid = false;
        location.gate!.complete();
        await load;

        expect(service.requested, isEmpty);
        expect(viewModel.state, isA<WeatherLoading>());
      },
    );

    test('a response arriving after dispose is discarded', () async {
      final vm = WeatherViewModel(
        locationService: location,
        repository: newRepository(),
        isSessionValid: () => true,
      );
      service.gate = Completer<void>();
      final load = vm.load();
      await Future<void>.delayed(Duration.zero);

      vm.dispose();
      service.gate!.complete();
      await load;

      expect(vm.state, isA<WeatherLoading>());
    });
  });
}
