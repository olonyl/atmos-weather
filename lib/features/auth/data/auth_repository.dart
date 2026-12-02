import 'package:atmos_weather/features/auth/data/session.dart';

/// Verifies credentials and issues sessions.
///
/// A real implementation would call an identity provider or a backend that
/// owns the session; the in-memory one exists for the demo.
abstract interface class AuthRepository {
  /// Throws [InvalidCredentialsException] when the credentials are wrong.
  Future<Session> signIn({required String email, required String password});
}

/// Deliberately carries no detail: the UI must not reveal whether the email
/// or the password was the wrong one.
class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();

  @override
  String toString() => 'InvalidCredentialsException';
}
