import 'package:atmos_weather/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded, softly bordered panel on top of the page background.
class AtmosCard extends StatelessWidget {
  const AtmosCard({
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.radius = 24,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  static BoxDecoration decoration({double radius = 24}) => BoxDecoration(
    color: const Color(0xE6152747),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AtmosColors.surfaceBorder),
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: decoration(radius: radius),
      child: Padding(padding: padding, child: child),
    );
  }
}
