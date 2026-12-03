import 'package:atmos_weather/app/app.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_clock.dart';
import '../../../support/lifecycle.dart';
import '../../../support/weather_fakes.dart';

// Only visible while signed in.
const _weatherPageMarker = 'Show weather for my location';

void main() {
  late FakeClock clock;
  late AuthViewModel viewModel;
  late FakeLocationService location;
  late FakeWeatherService weatherService;

  setUp(() {
    clock = FakeClock();
    viewModel = AuthViewModel(
      repository: InMemoryAuthRepository(clock: clock.call),
      clock: clock.call,
    );
    location = FakeLocationService();
    weatherService = FakeWeatherService(clock.call);
  });

  tearDown(() => viewModel.dispose());

  Future<void> pumpApp(WidgetTester tester, {DemoAccount? demo}) =>
      tester.pumpWidget(
        AtmosApp(
          authViewModel: viewModel,
          demoAccount: demo,
          // Same wiring as main.dart: a new repository (and cache) per session.
          createWeatherViewModel: () => WeatherViewModel(
            locationService: location,
            repository: WeatherRepository(
              service: weatherService,
              clock: clock.call,
            ),
            isSessionValid: viewModel.checkSession,
          ),
        ),
      );

  Future<void> signIn(
    WidgetTester tester, {
    String email = InMemoryAuthRepository.demoEmail,
    String password = InMemoryAuthRepository.demoPassword,
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  group('demo credentials', () {
    const demo = DemoAccount(
      email: InMemoryAuthRepository.demoEmail,
      password: InMemoryAuthRepository.demoPassword,
    );

    String textOf(WidgetTester tester, int field) => tester
        .widget<TextField>(find.byType(TextField).at(field))
        .controller!
        .text;

    testWidgets('the button fills both fields and they stay filled', (
      tester,
    ) async {
      await pumpApp(tester, demo: demo);

      await tester.tap(find.text('Use demo credentials'));
      await tester.pump();

      expect(textOf(tester, 0), demo.email);
      expect(textOf(tester, 1), demo.password);
    });

    testWidgets('filling clears earlier "required" errors and can sign in', (
      tester,
    ) async {
      await pumpApp(tester, demo: demo);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsOneWidget);

      await tester.tap(find.text('Use demo credentials'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text(_weatherPageMarker), findsOneWidget);
      viewModel.signOut(); // cancels the expiry timer
    });

    testWidgets('shows the public account, and nothing without one', (
      tester,
    ) async {
      await pumpApp(tester, demo: demo);
      expect(find.text('Public demo account'), findsOneWidget);
      expect(find.textContaining(demo.password), findsOneWidget);

      await pumpApp(tester);
      await tester.pump();
      expect(find.text('Public demo account'), findsNothing);
      expect(find.text('Use demo credentials'), findsNothing);
    });
  });

  testWidgets('login, see the weather page, then sign out', (tester) async {
    await pumpApp(tester);
    expect(find.text('Sign in to see the weather at your location.'), findsOne);

    await signIn(tester);
    expect(find.text(_weatherPageMarker), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text(_weatherPageMarker), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('weather and its cache do not survive a logout', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.text(_weatherPageMarker));
    await tester.pumpAndSettle();
    expect(find.text('21°C'), findsOneWidget);
    expect(weatherService.requested, hasLength(1));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await signIn(tester);

    expect(find.text('21°C'), findsNothing);
    expect(find.text(_weatherPageMarker), findsOneWidget);

    // Well within the ttl, yet the new session must not reuse the old data.
    await tester.tap(find.text(_weatherPageMarker));
    await tester.pumpAndSettle();
    expect(weatherService.requested, hasLength(2));
    viewModel.signOut(); // cancels the expiry timer
  });

  testWidgets('wrong credentials show a generic error and clear the password', (
    tester,
  ) async {
    await pumpApp(tester);

    await signIn(tester, password: 'wrong');

    expect(find.text('Incorrect email or password.'), findsOneWidget);
    expect(find.text(_weatherPageMarker), findsNothing);
    final password = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password.controller!.text, isEmpty);
  });

  testWidgets('empty fields are validated without calling sign-in', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('the password can be revealed', (tester) async {
    await pumpApp(tester);
    TextField password() =>
        tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password().obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(password().obscureText, isFalse);
  });

  testWidgets('expired session is caught when the app resumes', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    // Simulate a throttled background tab: time passes, no timer fires.
    clock.advance(const Duration(minutes: 31));
    backgroundAndResume(tester);
    await tester.pump();

    expect(find.text(_weatherPageMarker), findsNothing);
    expect(
      find.text('Your session expired. Please sign in again.'),
      findsOneWidget,
    );
  });
}
