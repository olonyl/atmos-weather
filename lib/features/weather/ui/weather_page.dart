import 'package:material_ui/material_ui.dart';

/// Placeholder until the weather slice replaces it.
class WeatherPage extends StatelessWidget {
  const WeatherPage({required this.onSignOut, super.key});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Atmos'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
        ],
      ),
      body: const Center(child: Text('Weather coming soon')),
    );
  }
}
