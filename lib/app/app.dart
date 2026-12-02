import 'package:atmos_weather/features/auth/ui/auth_gate.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/weather/ui/weather_page.dart';
import 'package:material_ui/material_ui.dart';

class AtmosApp extends StatelessWidget {
  const AtmosApp({required this.authViewModel, this.demoHint, super.key});

  final AuthViewModel authViewModel;
  final String? demoHint;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atmos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: AuthGate(
        viewModel: authViewModel,
        demoHint: demoHint,
        signedInBuilder: (context, session) =>
            WeatherPage(onSignOut: authViewModel.signOut),
      ),
    );
  }
}
