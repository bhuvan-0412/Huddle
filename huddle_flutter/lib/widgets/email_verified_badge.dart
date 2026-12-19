import '../core/material.dart';
import '../core/theme.dart';

/// Honest badge shown when a rider has verified a college or work email.
/// Never a bare "Verified" because email does not prove identity or gender.
class EmailVerifiedBadge extends StatelessWidget {
  const EmailVerifiedBadge({super.key, this.color});

  /// Text/icon colour on coloured screens.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? HuddleColors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.verified_outlined, size: 15, color: fg),
        const SizedBox(width: 4),
        Text(
          'Email verified',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Quiet banner displayed on every step of a Demo mode practice ride.
class PracticeBanner extends StatelessWidget {
  const PracticeBanner({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? HuddleColors.ink;
    final bg = color == null
        ? HuddleColors.panel
        : color!.withValues(alpha: 0.14);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Practice ride. Asha and Ravi aren't real people.",
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
