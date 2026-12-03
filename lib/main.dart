import 'package:atmos_weather/app/app.dart';
import 'package:atmos_weather/core/clock.dart';
import 'package:atmos_weather/features/auth/data/in_memory_auth_repository.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:atmos_weather/features/weather/data/geolocator_location_service.dart';
import 'package:atmos_weather/features/weather/data/open_meteo_weather_service.dart';
import 'package:atmos_weather/features/weather/data/weather_repository.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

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

  final locationService = GeolocatorLocationService();
  final weatherService = OpenMeteoWeatherService(
    client: http.Client(),
    clock: systemClock,
  );

  runApp(
    AtmosApp(
      authViewModel: authViewModel,
      // A new repository per session, so nothing it holds outlives a logout.
      createWeatherViewModel: () => WeatherViewModel(
        locationService: locationService,
        repository: WeatherRepository(
          service: weatherService,
          clock: systemClock,
        ),
        isSessionValid: authViewModel.checkSession,
      ),
      demoAccount: const DemoAccount(
        email: InMemoryAuthRepository.demoEmail,
        password: InMemoryAuthRepository.demoPassword,
      ),
    ),
  );
}
