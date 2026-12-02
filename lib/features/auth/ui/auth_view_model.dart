import 'dart:async';

import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/auth/data/auth_repository.dart';
import 'package:atmos_weather/features/auth/data/session.dart';
import 'package:atmos_weather/features/auth/ui/auth_state.dart';
import 'package:flutter/foundation.dart';

/// Owns the session and enforces its expiry.
///
/// Expiry is enforced by comparing timestamps against the injected clock in
/// [checkSession]; the timer only makes the UI react without user input, since
/// browsers throttle timers in background tabs. Client-side expiry is a demo
/// mechanism, not a security boundary: a real one lives on the server.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this._repository, required this._clock});

  final AuthRepository _repository;
  final Clock _clock;

  AuthState _state = const SignedOut();
  Timer? _expiryTimer;
  // Bumped whenever the session changes so late results are discarded.
  int _generation = 0;
  bool _disposed = false;

  AuthState get state => _state;

  Future<void> signIn({required String email, required String password}) async {
    if (_state is SigningIn || _state is SignedIn) return;

    final generation = ++_generation;
    _setState(const SigningIn());
    try {
      final session = await _repository.signIn(
        email: email,
        password: password,
      );
      if (generation != _generation) return;
      _setState(SignedIn(session));
      _scheduleExpiry(session);
    } on InvalidCredentialsException {
      if (generation != _generation) return;
      _setState(const SignedOut(notice: SignedOutNotice.invalidCredentials));
    } on Exception {
      if (generation != _generation) return;
      _setState(const SignedOut(notice: SignedOutNotice.unavailable));
    }
  }

  void signOut() {
    _generation++;
    _expiryTimer?.cancel();
    _setState(const SignedOut());
  }

  /// Returns whether there is a valid session, signing out if it has expired.
  /// Call it before any protected action and when the app becomes active.
  bool checkSession() {
    final state = _state;
    if (state is! SignedIn) return false;
    if (state.session.isExpiredAt(_clock())) {
      _generation++;
      _expiryTimer?.cancel();
      _setState(const SignedOut(notice: SignedOutNotice.sessionExpired));
      return false;
    }
    return true;
  }

  void _scheduleExpiry(Session session) {
    _expiryTimer?.cancel();
    final remaining = session.expiresAt.difference(_clock());
    _expiryTimer = Timer(remaining.isNegative ? Duration.zero : remaining, () {
      if (checkSession()) _scheduleExpiry(session);
    });
  }

  void _setState(AuthState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _expiryTimer?.cancel();
    super.dispose();
  }
}
