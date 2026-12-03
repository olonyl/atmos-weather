import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:atmos_weather/features/auth/ui/login_page.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_page.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_clock.dart';
import '../support/weather_fakes.dart';

// Phone, large phone, tablet, laptop and desktop, around the breakpoints.
const _widths = [
  320.0,
  390.0,
  599.0,
  600.0,
  768.0,
  839.0,
  840.0,
  1024.0,
  1440.0,
];

/// Layout problems reported while a test runs, with Flutter's full report
/// (which widget overflowed, by how much).
final _layoutReports = <String>[];

/// Must run inside the test body: the test binding installs its own error
/// handler when the body starts, so an earlier one would be replaced.
void _captureLayoutErrors() {
  _layoutReports.clear();
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    _layoutReports.add(details.toString());
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

void expectNoLayoutErrors(WidgetTester tester) {
  tester.takeException(); // the same error, already recorded in the reports
  expect(_layoutReports, isEmpty, reason: _layoutReports.join('\n\n'));
}

// The test font (Ahem) is about twice as wide as the real one, so text scale
// 1.0 here is already a demanding case; 1.5 is far beyond what people use.
const _textScales = [1.0, 1.5];

void main() {
  late FakeClock clock;

  setUp(() => clock = FakeClock());

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required Widget home,
  }) async {
    _captureLayoutErrors();
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(theme: AtmosTheme.dark(), home: home),
      ),
    );
  }

  for (final width in _widths) {
    for (final scale in _textScales) {
      testWidgets('login at ${width.toInt()}px, text x$scale', (tester) async {
        final auth = AuthViewModel(
          repository: InMemoryAuthRepository(clock: clock.call),
          clock: clock.call,
        );
        addTearDown(auth.dispose);

        await pump(
          tester,
          width: width,
          textScale: scale,
          home: LoginPage(
            viewModel: auth,
            demoAccount: const DemoAccount(email: 'a@b.c', password: 'secret'),
          ),
        );

        expectNoLayoutErrors(tester);
        expect(find.text('Welcome back'), findsOneWidget);
      });

      testWidgets('weather at ${width.toInt()}px, text x$scale', (
        tester,
      ) async {
        final service = FakeWeatherService(clock.call)
          ..condition = WeatherCondition.thunderstormWithHail
          ..isDay = false;
        await pump(
          tester,
          width: width,
          textScale: scale,
          home: WeatherPage(
            createViewModel: () => WeatherViewModel(
              locationService: FakeLocationService(),
              repository: WeatherRepository(
                service: service,
                clock: clock.call,
              ),
              isSessionValid: () => true,
            ),
            onSignOut: () {},
          ),
        );
        await tester.ensureVisible(find.text('Show weather for my location'));
        await tester.tap(find.text('Show weather for my location'));
        await tester.pumpAndSettle();

        expectNoLayoutErrors(tester);
        expect(find.text('Current location'), findsOneWidget);
        expect(find.text('Humidity'), findsOneWidget);
      });
    }
  }
}
