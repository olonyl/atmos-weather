import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/atmos_background.dart';
import 'package:atmos_weather/features/auth/ui/auth_gate.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:atmos_weather/features/weather/ui/weather_page.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:material_ui/material_ui.dart';

class AtmosApp extends StatelessWidget {
  const AtmosApp({
    required this.authViewModel,
    required this.createWeatherViewModel,
    this.demoAccount,
    super.key,
  });

  final AuthViewModel authViewModel;

  /// Builds the per-session weather state; see [WeatherViewModel].
  final WeatherViewModel Function() createWeatherViewModel;
  final DemoAccount? demoAccount;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atmos',
      debugShowCheckedModeBanner: false,
      theme: AtmosTheme.dark(),
      builder: (context, child) => AtmosBackground(child: child!),
      home: AuthGate(
        viewModel: authViewModel,
        demoAccount: demoAccount,
        signedInBuilder: (context, session) => WeatherPage(
          createViewModel: createWeatherViewModel,
          onSignOut: authViewModel.signOut,
        ),
      ),
    );
  }
}
