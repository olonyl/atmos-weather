import 'dart:async';

import 'package:atmos_weather/features/auth/data/auth_repository.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/data/session.dart';
import 'package:atmos_weather/features/auth/ui/auth_state.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_clock.dart';

const _lifetime = Duration(minutes: 30);

class _PendingRepository implements AuthRepository {
  final completer = Completer<Session>();

  @override
  Future<Session> signIn({required String email, required String password}) =>
      completer.future;
}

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

  Future<void> signInAsDemo() => viewModel.signIn(
    email: InMemoryAuthRepository.demoEmail,
    password: InMemoryAuthRepository.demoPassword,
  );

  test('starts signed out without a notice', () {
    final state = viewModel.state;

    expect(state, isA<SignedOut>());
    expect((state as SignedOut).notice, isNull);
  });

  test('valid credentials sign in', () async {
    await signInAsDemo();

    expect(viewModel.state, isA<SignedIn>());
    expect(viewModel.checkSession(), isTrue);
  });

  test('invalid credentials stay signed out with a notice', () async {
    await viewModel.signIn(email: 'x@y.z', password: 'nope');

    final state = viewModel.state as SignedOut;
    expect(state.notice, SignedOutNotice.invalidCredentials);
  });

  test('signOut clears the session without a notice', () async {
    await signInAsDemo();

    viewModel.signOut();

    final state = viewModel.state as SignedOut;
    expect(state.notice, isNull);
    expect(viewModel.checkSession(), isFalse);
  });

  group('expiry', () {
    test(
      'is valid just before the boundary and expired exactly at it',
      () async {
        await signInAsDemo();

        clock.advance(_lifetime - const Duration(milliseconds: 1));
        expect(viewModel.checkSession(), isTrue);

        clock.advance(const Duration(milliseconds: 1));
        expect(viewModel.checkSession(), isFalse);
        expect(
          (viewModel.state as SignedOut).notice,
          SignedOutNotice.sessionExpired,
        );
      },
    );

    test('does not depend on the timer having fired', () async {
      await signInAsDemo();

      clock.advance(_lifetime * 2);

      // No timer was pumped: checking alone must enforce the expiry.
      expect(viewModel.checkSession(), isFalse);
    });

    testWidgets('timer signs out when the session expires', (tester) async {
      await signInAsDemo();

      clock.advance(_lifetime);
      await tester.pump(_lifetime);

      expect(viewModel.state, isA<SignedOut>());
      expect(
        (viewModel.state as SignedOut).notice,
        SignedOutNotice.sessionExpired,
      );
    });

    testWidgets('timer that fires early re-arms instead of signing out', (
      tester,
    ) async {
      await signInAsDemo();

      // The clock has not reached expiry although the timer fired.
      await tester.pump(_lifetime);

      expect(viewModel.state, isA<SignedIn>());
      viewModel.signOut(); // cancels the re-armed timer
    });
  });

  group('pending sign-in', () {
    test('result is discarded if the user signed out meanwhile', () async {
      final pending = _PendingRepository();
      final vm = AuthViewModel(repository: pending, clock: clock.call);
      addTearDown(vm.dispose);

      final attempt = vm.signIn(email: 'a', password: 'b');
      expect(vm.state, isA<SigningIn>());
      vm.signOut();
      pending.completer.complete(
        Session(token: 't', expiresAt: clock().add(_lifetime)),
      );
      await attempt;

      expect(vm.state, isA<SignedOut>());
    });

    test('ignores a second sign-in while one is in flight', () async {
      final pending = _PendingRepository();
      final vm = AuthViewModel(repository: pending, clock: clock.call);
      addTearDown(vm.dispose);

      final first = vm.signIn(email: 'a', password: 'b');
      await vm.signIn(email: 'a', password: 'b');
      pending.completer.complete(
        Session(token: 't', expiresAt: clock().add(_lifetime)),
      );
      await first;

      expect(vm.state, isA<SignedIn>());
    });

    test('repository failures surface as unavailable', () async {
      final vm = AuthViewModel(
        repository: _ThrowingRepository(),
        clock: clock.call,
      );
      addTearDown(vm.dispose);

      await vm.signIn(email: 'a', password: 'b');

      expect((vm.state as SignedOut).notice, SignedOutNotice.unavailable);
    });
  });
}

class _ThrowingRepository implements AuthRepository {
  @override
  Future<Session> signIn({required String email, required String password}) =>
      Future.error(Exception('boom'));
}
