import 'package:huddle_client/huddle_client.dart';

import '../core/format.dart';
import '../core/material.dart';
import '../core/theme.dart';
import 'common.dart';
import 'email_verified_badge.dart';

/// One party on the board: minutes left, where it drops, and its seats.
class BoardRow extends StatelessWidget {
  const BoardRow({
    super.key,
    required this.party,
    this.onTap,
    this.big = false,
    this.detail,
    this.trailing,
  });

  final PartyView party;
  final VoidCallback? onTap;

  /// Sized for a projector, on the dark board.
  final bool big;

  /// Replaces the line under the destination.
  final String? detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scale = big ? 1.7 : 1.0;
    final ink = big ? Colors.white : HuddleColors.ink;
    final quiet = big ? const Color(0xFFCFE0D7) : HuddleColors.muted;
    TextStyle sized(TextStyle? s, Color color) =>
        s!.copyWith(fontSize: s.fontSize! * scale, color: color);
    final facts = [
      if (party.pickupDistanceM != null && party.pickupDistanceM! > 0)
        '${party.place.name}, ${metres(party.pickupDistanceM!)} away',
      '${vehicleName(party.vehicle)}, ${rupees(party.quotedFare)} quoted',
      if (party.womenOnly) 'women only',
      if (party.joinMode == JoinMode.approve) 'leader approves',
    ].join(', ');
    return Flash(
      // A new party or a seat taken lights the row up on every phone.
      trigger: (party.seatsTaken, party.leavesAt, party.quotedFare),
      strength: big ? 0.55 : 0.8,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: big ? 32 : 20,
            vertical: 14 * scale,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56 * scale,
                child: Ticking(
                  builder: (_) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${minutesUntil(party.leavesAt)}',
                        style:
                            sized(
                              text.headlineMedium,
                              big ? HuddleColors.lilac : ink,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      Text('min', style: sized(text.bodySmall, quiet)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(party.dropLabel, style: sized(text.titleMedium, ink)),
                    if (party.leaderEmailVerified && !big)
                      Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 2),
                        child: EmailVerifiedBadge(color: ink),
                      ),
                    Text(detail ?? facts, style: sized(text.bodySmall, quiet)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing ?? Seats(party: party, scale: scale, dark: big),
            ],
          ),
        ),
      ),
    );
  }
}

/// A person for every seat taken and an outline for every free one.
class Seats extends StatelessWidget {
  const Seats({
    super.key,
    required this.party,
    this.scale = 1,
    this.dark = false,
  });

  final PartyView party;
  final double scale;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final free = party.seats - party.seatsTaken;
    final taken = dark ? HuddleColors.lilac : HuddleColors.ink;
    final open = dark ? const Color(0xFF8FB5A3) : HuddleColors.muted;
    return Semantics(
      label: '$free of ${party.seats} seats free',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < party.seats; i++)
                Icon(
                  i < party.seatsTaken ? Icons.person : Icons.person_outline,
                  size: 20 * scale,
                  color: i < party.seatsTaken ? taken : open,
                ),
            ],
          ),
          Text(
            free == 0 ? 'Full' : '$free free',
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              fontSize: 15 * scale,
              color: dark ? Colors.white : HuddleColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lights up in lilac and fades when it appears or [trigger] changes.
class Flash extends StatefulWidget {
  const Flash({
    super.key,
    required this.trigger,
    required this.child,
    this.strength = 0.8,
  });

  final Object trigger;
  final double strength;
  final Widget child;

  @override
  State<Flash> createState() => _FlashState();
}

class _FlashState extends State<Flash> with SingleTickerProviderStateMixin {
  late final _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void didUpdateWidget(Flash old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _glow.forward(from: 0);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _glow,
    builder: (_, child) => Material(
      color: HuddleColors.lilac.withValues(
        alpha:
            (1 - Curves.easeOutCubic.transform(_glow.value)) * widget.strength,
      ),
      child: child,
    ),
    child: widget.child,
  );
}
