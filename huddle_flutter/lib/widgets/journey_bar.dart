import '../core/material.dart';
import '../core/theme.dart';

/// The four parts of a shared ride, the same on every screen.
enum JourneyStep {
  gather('Gather'),
  meet('Meet'),
  ride('Ride'),
  home('Home');

  const JourneyStep(this.label);

  final String label;
}

/// Shows how far along the ride is.
class JourneyBar extends StatelessWidget {
  const JourneyBar({
    super.key,
    required this.step,
    this.color = HuddleColors.ink,
  });

  final JourneyStep step;

  /// Line and text colour, for a coloured screen.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.labelMedium!;
    return Semantics(
      label:
          'Step ${step.index + 1} of ${JourneyStep.values.length}: '
          '${step.label}',
      excludeSemantics: true,
      child: Row(
        spacing: 6,
        children: [
          for (final s in JourneyStep.values)
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: s == step ? 8 : 4,
                    margin: EdgeInsets.symmetric(vertical: s == step ? 0 : 2),
                    decoration: BoxDecoration(
                      color: s.index <= step.index
                          ? color
                          : color.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.label,
                      style: text.copyWith(
                        color: color,
                        fontWeight: s == step
                            ? FontWeight.w800
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
