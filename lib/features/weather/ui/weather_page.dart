import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/atmos_card.dart';
import 'package:atmos_weather/core/ui/atmos_logo.dart';
import 'package:atmos_weather/core/ui/breakpoints.dart';
import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/ui/current_conditions_card.dart';
import 'package:atmos_weather/features/weather/ui/metric_tile.dart';
import 'package:atmos_weather/features/weather/ui/weather_presentation.dart';
import 'package:atmos_weather/features/weather/ui/weather_state.dart';
import 'package:atmos_weather/features/weather/ui/weather_view_model.dart';
import 'package:material_ui/material_ui.dart';

const _maxContentWidth = 1120.0;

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
        final refreshing = state is WeatherLoaded && state.isRefreshing;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _PageWidth(
                  child: _Header(
                    onRefresh: state is WeatherLoaded && !refreshing
                        ? _forceRefresh
                        : null,
                    showRefresh: state is WeatherLoaded,
                    refreshing: refreshing,
                    onSignOut: widget.onSignOut,
                  ),
                ),
                if (refreshing) const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: SingleChildScrollView(
                    child: _PageWidth(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: switch (state) {
                          WeatherIdle() => _Centered(
                            child: _IdleView(onStart: _viewModel.load),
                          ),
                          WeatherLoading(:final stage) => _Centered(
                            child: _LoadingView(stage: stage),
                          ),
                          WeatherLoaded(:final weather) => _Dashboard(
                            weather: weather,
                          ),
                          WeatherFailed(:final problem) => _Centered(
                            child: _FailedView(
                              title: problem.title,
                              hint: problem.hint,
                              onRetry: _forceRefresh,
                            ),
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Centers content and caps its width, with margins that follow the screen.
class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 24),
          child: child,
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: AtmosCard(padding: const EdgeInsets.all(28), child: child),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.showRefresh,
    required this.refreshing,
    required this.onRefresh,
    required this.onSignOut,
  });

  final bool showRefresh;
  final bool refreshing;
  final VoidCallback? onRefresh;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < Breakpoints.compact;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Shrinks on very narrow screens instead of pushing the buttons out.
          Flexible(child: AtmosLogo(size: compact ? 28 : 34)),
          if (width >= Breakpoints.wide) ...[
            const SizedBox(width: 16),
            const SizedBox(
              height: 24,
              child: VerticalDivider(
                width: 1,
                color: AtmosColors.surfaceBorder,
              ),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                'A clearer view of your day.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(
                  color: AtmosColors.onSurfaceMuted,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (showRefresh) ...[
            _HeaderAction(
              tooltip: 'Refresh',
              icon: refreshing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: 'Refresh',
              compact: compact,
              onPressed: onRefresh,
            ),
            const SizedBox(width: 8),
          ],
          _HeaderAction(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            label: 'Sign out',
            compact: compact,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}

/// A labeled button on wide screens, an icon button on compact ones.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.compact,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final String label;
  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return IconButton(tooltip: tooltip, icon: icon, onPressed: onPressed);
    }
    // The visible label already names the button; no tooltip, which screen
    // readers would announce a second time.
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final humidity = MetricTile(
      icon: Icons.water_drop,
      label: 'Humidity',
      value: '${weather.humidityPercent}%',
      caption: 'Relative humidity',
    );
    final wind = MetricTile(
      icon: Icons.air,
      label: 'Wind speed',
      value: '${weather.windSpeedKmh.round()} km/h',
      caption: 'At 10 m height',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= Breakpoints.wide - 48;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: CurrentConditionsCard(weather: weather),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: humidity),
                          const SizedBox(height: 24),
                          Expanded(child: wind),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              CurrentConditionsCard(weather: weather),
              const SizedBox(height: 16),
              humidity,
              const SizedBox(height: 16),
              wind,
            ],
            const SizedBox(height: 32),
            const _Footer(),
          ],
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        const AtmosLogo(size: 24),
        Text(
          'Weather data by Open-Meteo.com (CC BY 4.0)',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AtmosColors.onSurfaceMuted),
        ),
      ],
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StatusBadge(icon: Icons.my_location, color: AtmosColors.primary),
        const SizedBox(height: 20),
        Text(
          'Weather at your location',
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Your browser will ask for permission to read your location. It is '
          'rounded to about 1 km, sent once to Open-Meteo to get the '
          'weather, and never stored.',
          style: text.bodyMedium?.copyWith(color: AtmosColors.onSurfaceMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: onStart,
          child: const Text('Show weather for my location'),
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.stage});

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
          const SizedBox(height: 20),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({
    required this.title,
    required this.hint,
    required this.onRetry,
  });

  final String title;
  final String hint;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _StatusBadge(icon: Icons.cloud_off, color: AtmosColors.error),
          const SizedBox(height: 20),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            hint,
            style: text.bodyMedium?.copyWith(color: AtmosColors.onSurfaceMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withAlpha(36),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Icon(icon, size: 36, color: color),
          ),
        ),
      ),
    );
  }
}
