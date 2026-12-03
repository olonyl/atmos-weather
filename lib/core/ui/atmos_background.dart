import 'package:atmos_weather/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The page background: a vertical gradient with a soft glow. Painted once
/// behind the navigator, so screens just use transparent scaffolds.
class AtmosBackground extends StatelessWidget {
  const AtmosBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AtmosColors.backgroundTop, AtmosColors.backgroundBottom],
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.8, -0.9),
            radius: 1.1,
            colors: [Color(0x1F6EC1FF), Color(0x006EC1FF)],
          ),
        ),
        child: child,
      ),
    );
  }
}
