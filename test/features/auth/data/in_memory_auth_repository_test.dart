import 'package:atmos_weather/features/auth/data/auth_repository.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_clock.dart';

void main() {
  late FakeClock clock;
  late InMemoryAuthRepository repository;

  setUp(() {
    clock = FakeClock();
    repository = InMemoryAuthRepository(clock: clock.call);
  });

  Future<void> signInWith(String email, String password) =>
      repository.signIn(email: email, password: password);

  test(
    'issues a UTC session that expires after the default lifetime',
    () async {
      final session = await repository.signIn(
        email: InMemoryAuthRepository.demoEmail,
        password: InMemoryAuthRepository.demoPassword,
      );

      expect(session.expiresAt.isUtc, isTrue);
      expect(session.expiresAt, clock().add(const Duration(minutes: 30)));
    },
  );

  test('honours a custom session lifetime', () async {
    repository = InMemoryAuthRepository(
      clock: clock.call,
      sessionLifetime: const Duration(minutes: 5),
    );

    final session = await repository.signIn(
      email: InMemoryAuthRepository.demoEmail,
      password: InMemoryAuthRepository.demoPassword,
    );

    expect(session.expiresAt, clock().add(const Duration(minutes: 5)));
  });

  test('normalizes the email but not the password', () async {
    await signInWith(
      '  ${InMemoryAuthRepository.demoEmail.toUpperCase()} ',
      InMemoryAuthRepository.demoPassword,
    );

    expect(
      signInWith(
        InMemoryAuthRepository.demoEmail,
        InMemoryAuthRepository.demoPassword.toLowerCase(),
      ),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });

  test('rejects unknown email and wrong password the same way', () {
    expect(
      signInWith('nobody@example.com', InMemoryAuthRepository.demoPassword),
      throwsA(isA<InvalidCredentialsException>()),
    );
    expect(
      signInWith(InMemoryAuthRepository.demoEmail, 'wrong'),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });

  test('issues a different token for every sign-in', () async {
    final first = await repository.signIn(
      email: InMemoryAuthRepository.demoEmail,
      password: InMemoryAuthRepository.demoPassword,
    );
    final second = await repository.signIn(
      email: InMemoryAuthRepository.demoEmail,
      password: InMemoryAuthRepository.demoPassword,
    );

    expect(first.token, isNot(second.token));
    expect(first.token.length, greaterThanOrEqualTo(32));
  });
}
