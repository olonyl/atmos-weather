import 'package:atmos_weather/features/auth/data/session.dart';

/// Why the user is looking at the login screen, when it is not a fresh visit.
enum SignedOutNotice { invalidCredentials, sessionExpired, unavailable }

sealed class AuthState {
  const AuthState();
}

final class SignedOut extends AuthState {
  const SignedOut({this.notice});

  final SignedOutNotice? notice;
}

final class SigningIn extends AuthState {
  const SigningIn();
}

final class SignedIn extends AuthState {
  const SignedIn(this.session);

  final Session session;
}
