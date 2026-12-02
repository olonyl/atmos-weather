import 'package:atmos_weather/app/app.dart';
import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:flutter/widgets.dart';

// Non-secret tuning knob; lets reviewers try expiry quickly, e.g.
// flutter run -d chrome --dart-define=SESSION_MINUTES=1
const _sessionMinutes = int.fromEnvironment(
  'SESSION_MINUTES',
  defaultValue: 30,
);

void main() {
  final authViewModel = AuthViewModel(
    repository: InMemoryAuthRepository(
      clock: systemClock,
      sessionLifetime: const Duration(minutes: _sessionMinutes),
    ),
    clock: systemClock,
  );

  runApp(
    AtmosApp(
      authViewModel: authViewModel,
      demoHint:
          'Demo account (public, not a real credential)\n'
          'Email: ${InMemoryAuthRepository.demoEmail}\n'
          'Password: ${InMemoryAuthRepository.demoPassword}',
    ),
  );
}
