import 'package:atmos_weather/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The Atmos mark: a sun peeking out from behind a cloud.
class AtmosMark extends StatelessWidget {
  const AtmosMark({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Icon(
                Icons.sunny,
                size: size * 0.66,
                color: AtmosColors.sun,
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Icon(
                Icons.cloud,
                size: size * 0.86,
                color: AtmosColors.cloud,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mark plus the "atmos." wordmark.
class AtmosLogo extends StatelessWidget {
  const AtmosLogo({this.size = 32, this.showWordmark = true, super.key});

  /// Height of the mark; the wordmark scales with it.
  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Atmos',
      child: ExcludeSemantics(
        // Scales down rather than overflowing when space or text size is tight.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AtmosMark(size: size),
              if (showWordmark) ...[
                SizedBox(width: size * 0.3),
                Text.rich(
                  const TextSpan(
                    text: 'atmos',
                    children: [
                      TextSpan(
                        text: '.',
                        style: TextStyle(color: AtmosColors.primary),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: size * 0.95,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -size * 0.04,
                    height: 1,
                    color: AtmosColors.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
