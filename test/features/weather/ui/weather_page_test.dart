import 'dart:async';

import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_icon.dart';
import 'package:atmos_weather/features/weather/ui/weather_page.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_clock.dart';
import '../../../support/lifecycle.dart';
import '../../../support/weather_fakes.dart';

void main() {
  late FakeClock clock;
  late FakeLocationService location;
  late FakeWeatherService service;
  late int signOuts;

  setUp(() {
    clock = FakeClock();
    location = FakeLocationService();
    service = FakeWeatherService(clock.call);
    signOuts = 0;
  });

  WeatherViewModel createViewModel() => WeatherViewModel(
    locationService: location,
    repository: WeatherRepository(service: service, clock: clock.call),
    isSessionValid: () => true,
  );

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: WeatherPage(
        createViewModel: createViewModel,
        onSignOut: () => signOuts++,
      ),
    ),
  );

  Future<void> tapShowWeather(WidgetTester tester) async {
    await tester.tap(find.text('Show weather for my location'));
    await tester.pumpAndSettle();
  }

  testWidgets('explains the location use and does not ask on its own', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.textContaining('never stored'), findsOneWidget);
    expect(find.text('Refresh'), findsNothing);
    expect(location.calls, 0);
  });

  testWidgets('shows the weather with its attribution', (tester) async {
    await pumpPage(tester);

    await tapShowWeather(tester);

    expect(find.text('21°C'), findsOneWidget);
    expect(find.text('Overcast'), findsOneWidget);
    expect(find.text('Feels like 20°C'), findsOneWidget);
    expect(find.text('48%'), findsOneWidget);
    expect(find.text('4 km/h'), findsOneWidget);
    expect(find.textContaining('Open-Meteo.com'), findsOneWidget);
    expect(find.text('Refresh'), findsOneWidget);
  });

  testWidgets('names the place generically and shows the rounded position', (
    tester,
  ) async {
    await pumpPage(tester);

    await tapShowWeather(tester);

    expect(find.text('Current location'), findsOneWidget);
    expect(find.textContaining('19.43, -99.13'), findsOneWidget);
  });

  testWidgets('each measurement appears only once', (tester) async {
    await pumpPage(tester);

    await tapShowWeather(tester);

    expect(find.textContaining('Feels like'), findsOneWidget);
    expect(find.textContaining('48%'), findsOneWidget);
    expect(find.textContaining('km/h'), findsOneWidget);
  });

  group('icon follows the weather and the time of day', () {
    // Only inside the weather panel: the brand mark has its own sun.
    List<IconData?> heroIcons(WidgetTester tester) => tester
        .widgetList<Icon>(
          find.descendant(
            of: find.byType(WeatherIcon),
            matching: find.byType(Icon),
          ),
        )
        .map((i) => i.icon)
        .toList();

    testWidgets('clear sky by day shows the sun, not the moon', (tester) async {
      service
        ..condition = WeatherCondition.clear
        ..isDay = true;
      await pumpPage(tester);

      await tapShowWeather(tester);

      expect(heroIcons(tester), [Icons.sunny]);
    });

    testWidgets('clear sky by night shows the moon, not the sun', (
      tester,
    ) async {
      service
        ..condition = WeatherCondition.clear
        ..isDay = false;
      await pumpPage(tester);

      await tapShowWeather(tester);

      expect(heroIcons(tester), [Icons.nightlight_round]);
    });

    testWidgets('a refresh updates the icon with the new conditions', (
      tester,
    ) async {
      await pumpPage(tester);
      await tapShowWeather(tester);
      expect(heroIcons(tester), [Icons.cloud]);

      service.condition = WeatherCondition.rain;
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(heroIcons(tester), [
        Icons.cloud,
        Icons.water_drop,
        Icons.water_drop,
      ]);

      service.condition = WeatherCondition.thunderstorm;
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(heroIcons(tester), [Icons.cloud, Icons.bolt]);
    });
  });

  testWidgets('shows progress while locating', (tester) async {
    location.gate = Completer<void>();
    await pumpPage(tester);

    await tester.tap(find.text('Show weather for my location'));
    await tester.pump();

    expect(find.text('Finding your location…'), findsOneWidget);
    location.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('recovers from a denied permission', (tester) async {
    location.error = const WeatherException(WeatherProblem.permissionDenied);
    await pumpPage(tester);

    await tapShowWeather(tester);
    expect(find.text('Location access was denied.'), findsOneWidget);
    expect(find.textContaining('browser settings'), findsOneWidget);

    location.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('21°C'), findsOneWidget);
  });

  testWidgets('refresh bypasses the cache and updates the card', (
    tester,
  ) async {
    await pumpPage(tester);
    await tapShowWeather(tester);

    service
      ..temperatureC = 30
      ..condition = WeatherCondition.rain;
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    expect(find.text('30°C'), findsOneWidget);
    expect(find.text('Rain'), findsOneWidget);
    expect(location.calls, 1);
    expect(service.requested, hasLength(2));
  });

  testWidgets('returning to the tab reloads only once the data is stale', (
    tester,
  ) async {
    await pumpPage(tester);
    await tapShowWeather(tester);
    service.temperatureC = 18;

    clock.advance(const Duration(minutes: 2));
    backgroundAndResume(tester);
    await tester.pumpAndSettle();
    expect(find.text('21°C'), findsOneWidget);
    expect(service.requested, hasLength(1));

    clock.advance(const Duration(minutes: 9));
    backgroundAndResume(tester);
    await tester.pumpAndSettle();
    expect(find.text('18°C'), findsOneWidget);
    expect(service.requested, hasLength(2));
  });

  testWidgets('sign out is always available', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Sign out'));

    expect(signOuts, 1);
  });

  testWidgets('fits a 320px wide screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(2),
        ),
        child: MaterialApp(
          home: WeatherPage(createViewModel: createViewModel, onSignOut: () {}),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Show weather for my location'));
    await tapShowWeather(tester);

    expect(find.text('21°C'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
