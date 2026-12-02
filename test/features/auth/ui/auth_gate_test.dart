import 'package:atmos_weather/app/app.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_clock.dart';

void main() {
  late FakeClock clock;
  late AuthViewModel viewModel;

  setUp(() {
    clock = FakeClock();
    viewModel = AuthViewModel(
      repository: InMemoryAuthRepository(clock: clock.call),
      clock: clock.call,
    );
  });

  tearDown(() => viewModel.dispose());

  Future<void> pumpApp(WidgetTester tester) =>
      tester.pumpWidget(AtmosApp(authViewModel: viewModel));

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

  testWidgets('login, see the weather page, then sign out', (tester) async {
    await pumpApp(tester);
    expect(find.text('Sign in to see the weather at your location.'), findsOne);

    await signIn(tester);
    expect(find.text('Weather coming soon'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Weather coming soon'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('wrong credentials show a generic error and clear the password', (
    tester,
  ) async {
    await pumpApp(tester);

    await signIn(tester, password: 'wrong');

    expect(find.text('Incorrect email or password.'), findsOneWidget);
    expect(find.text('Weather coming soon'), findsNothing);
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
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();

    expect(find.text('Weather coming soon'), findsNothing);
    expect(
      find.text('Your session expired. Please sign in again.'),
      findsOneWidget,
    );
  });
}
