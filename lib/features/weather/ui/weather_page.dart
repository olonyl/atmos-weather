import 'package:atmos_weather/features/weather/ui/weather_card.dart';
import 'package:atmos_weather/features/weather/ui/weather_presentation.dart';
import 'package:atmos_weather/features/weather/ui/weather_state.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:material_ui/material_ui.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({
    required this.createViewModel,
    required this.onSignOut,
    super.key,
  });

  /// Called once per page lifetime, i.e. once per signed-in session.
  final WeatherViewModel Function() createViewModel;
  final VoidCallback onSignOut;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late final WeatherViewModel _viewModel = widget.createViewModel();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _viewModel.refreshIfStale);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  // Explicit user actions always bypass the cache.
  void _forceRefresh() => _viewModel.load(forceRefresh: true);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Atmos'),
            actions: [
              if (state is WeatherLoaded)
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh),
                  onPressed: state.isRefreshing ? null : _forceRefresh,
                ),
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout),
                onPressed: widget.onSignOut,
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: switch (state) {
                    WeatherIdle() => _Idle(onStart: _viewModel.load),
                    WeatherLoading(:final stage) => _Loading(stage: stage),
                    WeatherLoaded(:final weather, :final isRefreshing) =>
                      Column(
                        children: [
                          if (isRefreshing) const LinearProgressIndicator(),
                          const SizedBox(height: 16),
                          WeatherCard(weather: weather),
                        ],
                      ),
                    WeatherFailed(:final problem) => _Failed(
                      title: problem.title,
                      hint: problem.hint,
                      onRetry: _forceRefresh,
                    ),
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Idle extends StatelessWidget {
  const _Idle({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.my_location, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          'Weather at your location',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Your browser will ask for permission to read your location. It is '
          'rounded to about 1 km, sent once to Open-Meteo to get the '
          'weather, and never stored.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.my_location),
          label: const Text('Show weather for my location'),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.stage});

  final LoadStage stage;

  @override
  Widget build(BuildContext context) {
    final message = switch (stage) {
      LoadStage.locating => 'Finding your location…',
      LoadStage.fetching => 'Loading weather…',
    };
    return Semantics(
      liveRegion: true,
      label: message,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({
    required this.title,
    required this.hint,
    required this.onRetry,
  });

  final String title;
  final String hint;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(hint, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
