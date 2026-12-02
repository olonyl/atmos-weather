import 'dart:convert';
import 'dart:math';

import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/auth/data/auth_repository.dart';
import 'package:atmos_weather/features/auth/data/session.dart';

/// Demo authentication with a single public account.
///
/// The credentials are compared in plain text on purpose: anything shipped in
/// a web bundle is readable by the user, so hashing it would only simulate
/// security. This class is the stand-in for a server-side identity provider.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    required this._clock,
    this.sessionLifetime = defaultSessionLifetime,
    Random? random,
  }) : _random = random ?? Random.secure();

  static const demoEmail = 'demo@atmos.dev';
  static const demoPassword = 'Atmos-Demo-2026';
  static const defaultSessionLifetime = Duration(minutes: 30);

  final Duration sessionLifetime;
  final Clock _clock;
  final Random _random;

  @override
  Future<Session> signIn({
    required String email,
    required String password,
  }) async {
    final valid =
        email.trim().toLowerCase() == demoEmail && password == demoPassword;
    if (!valid) throw const InvalidCredentialsException();

    return Session(
      token: _newToken(),
      expiresAt: _clock().toUtc().add(sessionLifetime),
    );
  }

  String _newToken() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
