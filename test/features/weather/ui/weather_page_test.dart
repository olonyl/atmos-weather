import 'dart:async';

import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_problem.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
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
    expect(find.byTooltip('Refresh'), findsNothing);
    expect(location.calls, 0);
  });

  testWidgets('shows the weather with its attribution', (tester) async {
    await pumpPage(tester);

    await tapShowWeather(tester);

    expect(find.text('21°C'), findsOneWidget);
    expect(find.text('Overcast'), findsOneWidget);
    expect(find.text('Feels like'), findsOneWidget);
    expect(find.text('48%'), findsOneWidget);
    expect(find.text('4 km/h'), findsOneWidget);
    expect(find.textContaining('Open-Meteo.com'), findsOneWidget);
    expect(find.text('Near 19.43, -99.13'), findsOneWidget);
    expect(find.byTooltip('Refresh'), findsOneWidget);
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
    await tester.tap(find.byTooltip('Refresh'));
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

    await tester.tap(find.byTooltip('Sign out'));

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
