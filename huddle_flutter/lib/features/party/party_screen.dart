import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';
import 'forming_view.dart';
import 'go_view.dart';
import 'ride_view.dart';
import 'spot_screen.dart';
import 'summary_view.dart';

/// The party this person is in, at whatever stage it has reached.
class PartyScreen extends ConsumerStatefulWidget {
  const PartyScreen({super.key, required this.detail});

  final PartyDetail detail;

  @override
  ConsumerState<PartyScreen> createState() => _PartyScreenState();
}

class _PartyScreenState extends ConsumerState<PartyScreen> {
  @override
  void initState() {
    super.initState();
    _maybeOpenSpot(widget.detail);
  }

  @override
  void didUpdateWidget(covariant PartyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeOpenSpot(widget.detail);
  }

  void _maybeOpenSpot(PartyDetail detail) {
    if (detail.party.status != PartyStatus.going ||
        detail.me.status == MemberStatus.requested) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = ref
          .read(openedSpotProvider.notifier)
          .markOpened(detail.party.id);
      if (!first) return;
      push(context, SpotScreen(detail: detail, mode: SpotMode.colour));
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Going back shows the home screen. It never leaves the party.
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) ref.read(awayProvider.notifier).go(true);
    },
    child: switch (widget.detail.party.status) {
      PartyStatus.going => GoView(detail: widget.detail),
      PartyStatus.riding => RideView(detail: widget.detail),
      PartyStatus.done => SummaryView(detail: widget.detail),
      _ => FormingView(detail: widget.detail),
    },
  );
}

/// The bar on every stage, with a way home that keeps the party going.
PhoneBar partyBar(
  WidgetRef ref,
  PartyDetail detail, {
  List<Widget>? actions,
}) => PhoneBar(
  leading: IconButton(
    tooltip: 'Home. Your party stays open.',
    icon: const Icon(Icons.arrow_back),
    onPressed: () => ref.read(awayProvider.notifier).go(true),
  ),
  title: Text(detail.party.dropLabel),
  actions: actions,
);

/// Flashes and buzzes so a co-rider can spot this phone. It changes twice a
/// second, below the rate that can trigger seizures, and holds still when the
/// phone asks for less motion.
class FoundMe extends ConsumerStatefulWidget {
  const FoundMe(this.name, {super.key});

  final String name;

  @override
  ConsumerState<FoundMe> createState() => _FoundMeState();
}

class _FoundMeState extends ConsumerState<FoundMe> {
  int _beat = 0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    HapticFeedback.vibrate();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_beat >= 11) return _stop();
      setState(() => _beat++);
      HapticFeedback.vibrate();
    });
  }

  void _stop() => ref.read(lookedForProvider.notifier).by(null);

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bright = MediaQuery.disableAnimationsOf(context) || _beat.isEven;
    return Material(
      color: bright ? HuddleColors.lilac : HuddleColors.ink,
      child: InkWell(
        onTap: _stop,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              '${widget.name} is looking for you. Hold your phone up!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall!.copyWith(
                color: bright ? HuddleColors.ink : HuddleColors.lilac,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks before leaving, because the rest of the party is counting on it.
Future<void> confirmLeave(
  BuildContext context,
  WidgetRef ref,
  PartyDetail detail,
) async {
  final notifier = ref.read(partyProvider.notifier);
  final requested = detail.me.status == MemberStatus.requested;
  final consequence = !detail.me.isLeader
      ? 'Your seat opens up for someone else.'
      : detail.members.length < 2
      ? 'The party is cancelled.'
      : 'Whoever joined first becomes the leader.';
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(requested ? 'Take back your request?' : 'Leave this party?'),
      content: requested ? null : Text(consequence),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Stay'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(requested ? 'Take back' : 'Leave'),
        ),
      ],
    ),
  );
  if (sure == true) await notifier.leave();
}
