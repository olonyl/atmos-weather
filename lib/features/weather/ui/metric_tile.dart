import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/atmos_card.dart';
import 'package:material_ui/material_ui.dart';

/// One measurement: an icon, what it is, its value and where it comes from.
class MetricTile extends StatelessWidget {
  const MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: AtmosCard(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0x226EC1FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Icon(icon, size: 28, color: AtmosColors.primary),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: text.bodyMedium?.copyWith(
                        color: AtmosColors.onSurfaceMuted,
                      ),
                    ),
                    Text(value, style: text.headlineMedium),
                    if (caption != null)
                      Text(
                        caption!,
                        style: text.bodySmall?.copyWith(
                          color: AtmosColors.onSurfaceMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
