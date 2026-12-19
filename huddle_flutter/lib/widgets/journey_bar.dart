import '../core/material.dart';
import '../core/theme.dart';

/// The four parts of a shared ride, the same on every screen.
enum JourneyStep {
  gather('Gather', 'People join your party.'),
  meet('Meet', 'Find each other at the pickup.'),
  ride('Ride', 'Share your trip and talk to the driver.'),
  destination(
    'Destination',
    'See who to pay.',
  );

  const JourneyStep(this.label, this.summary);

  final String label;
  final String summary;
}

/// Shows how far along the ride is. Tapping a finished step looks back at it.
/// Tapping any other explains all four.
class JourneyBar extends StatelessWidget {
  const JourneyBar({super.key, required this.step, this.onLookBack});

  final JourneyStep step;

  final ValueChanged<JourneyStep>? onLookBack;

  void _showSteps(BuildContext context) {
    final text = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('How a ride works', style: text.titleLarge),
              const SizedBox(height: 12),
              for (final s in JourneyStep.values)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: s == step ? HuddleColors.panel : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: s == step ? HuddleColors.ink : HuddleColors.edge,
                      width: s == step ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        s.index < step.index
                            ? Icons.check_circle
                            : s == step
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: HuddleColors.ink,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s == step ? '${s.label} (now)' : s.label,
                              style: text.titleMedium,
                            ),
                            Text(s.summary, style: text.bodySmall),
                          ],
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

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final s in JourneyStep.values)
        Expanded(
          // "Destination" is longer, so give it more width rather than
          // shrinking its label at 320 px.
          flex: s == JourneyStep.destination ? 14 : 10,
          child: _step(context, s),
        ),
    ],
  );

  Widget _step(BuildContext context, JourneyStep s) {
    final done = s.index < step.index;
    final back = done ? onLookBack : null;
    final state = s == step
        ? ', now'
        : done
        ? ', done'
        : '';
    return Semantics(
      button: true,
      label:
          '${s.label}, step ${s.index + 1} of ${JourneyStep.values.length}'
          '$state. '
          '${back != null ? 'Tap to look back.' : 'Tap to see all steps.'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => back != null ? back(s) : _showSteps(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Container(
                height: s == step ? 8 : 4,
                margin: EdgeInsets.symmetric(vertical: s == step ? 0 : 2),
                decoration: BoxDecoration(
                  color: s.index <= step.index
                      ? HuddleColors.ink
                      : HuddleColors.ink.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.label,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  fontWeight: s == step ? FontWeight.w800 : FontWeight.w400,
                  decoration: back != null ? TextDecoration.underline : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
