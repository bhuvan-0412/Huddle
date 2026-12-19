import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import '../../widgets/journey_bar.dart';
import '../../widgets/rings.dart';
import '../home/route_map.dart';
import '../voice/driver_screen.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'look_back_screen.dart';
import 'member_row.dart';
import 'party_screen.dart';
import 'ride_links.dart';
import 'spot_screen.dart';
import 'vehicle_card.dart';

/// Measures distance in metres from the phone to [pickup] once, returning null
/// if location is refused or unavailable. Never stored or sent to the server.
typedef PickupDistanceReader = Future<double?> Function(Place pickup);

final pickupDistanceReaderProvider = Provider<PickupDistanceReader>(
  (ref) => (pickup) async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final here = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 8),
        ),
      );
      return Geolocator.distanceBetween(
        here.latitude,
        here.longitude,
        pickup.lat,
        pickup.lng,
      );
    } catch (_) {
      return null;
    }
  },
);

/// Checks location once (after explaining why) before calling `imHere`.
/// Within 300 m or when location is unavailable/refused: checks in directly.
/// Farther than 300 m: shows distance and offers "I'm here anyway".
Future<void> checkInWithLocation(
  BuildContext context,
  WidgetRef ref,
  PartyDetail detail,
) async {
  final distance = await ref.read(pickupDistanceReaderProvider)(
    detail.party.place,
  );
  if (!context.mounted) return;
  if (distance != null && distance > 300) {
    final anyway = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('You look ${metres(distance.round())} away'),
        content: const Text(
          'We checked your location once to confirm you are at the pickup. '
          'Your location is never stored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("I'm here anyway"),
          ),
        ],
      ),
    );
    if (anyway != true) return;
  }
  await client.party.imHere(detail.party.id);
}

/// Finding each other at the pickup, checking in and getting the vehicle.
class GoView extends ConsumerWidget {
  const GoView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final party = detail.party;
    final me = detail.me;
    final area = party.area;
    final text = Theme.of(context).textTheme;
    final share = detail.share;
    final meHere = me.status == MemberStatus.here;
    final alone = detail.members.length < 2;
    // Only the leader can keep it there, and a practice ride never is.
    final onBoard = me.isLeader && party.openAtMeet && !party.practice;
    final checkInLabel = me.bookedBy != null
        ? (meHere
              ? '${me.shownName} is checked in'
              : '${me.shownName} is here, and ${rupees(share)} is fine')
        : (meHere
              ? "You're checked in"
              : "I'm here, and ${rupees(share)} is fine");
    final missing = [
      for (final m in detail.members)
        if (m.status != MemberStatus.here)
          m.isMe ? (m.bookedBy != null ? m.shownName : 'you') : m.shownName,
    ];
    return Scaffold(
      appBar: partyBar(
        ref,
        detail,
        actions: [
          TextButton(
            onPressed: () async {
              try {
                await confirmLeave(context, ref, detail);
              } catch (error) {
                if (context.mounted) showMessage(context, messageOf(error));
              }
            },
            child: const Text('Leave'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: BottomActions(
        children: [
          if (onBoard)
            ActionButton(
              label: 'Wait 3 min',
              outlined: true,
              onPressed: () => client.party.wait(party.id, 3),
            ),
          if (me.isLeader && !meHere)
            ActionButton(
              label: checkInLabel,
              onPressed: () => checkInWithLocation(context, ref, detail),
            ),
          if (me.isLeader)
            ActionButton(
              label: alone
                  ? 'Start ride alone'
                  : missing.isEmpty
                  ? "We're all in, start"
                  : 'Waiting for ${missing.join(' and ')}',
              onPressed: missing.isEmpty
                  ? () => client.party.startRide(party.id)
                  : null,
            )
          else
            ActionButton(
              label: checkInLabel,
              icon: meHere ? Icons.check : null,
              onPressed: meHere
                  ? null
                  : () => checkInWithLocation(context, ref, detail),
            ),
        ],
      ),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              JourneyBar(
                step: JourneyStep.meet,
                onLookBack: (s) => lookBack(context, detail, s),
              ),
              if (party.practice) ...[
                const SizedBox(height: 12),
                const PracticeBanner(),
              ],
              const SizedBox(height: 20),
              Text(
                'Meet ${atPlace(party.place.name)}',
                style: text.displaySmall,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: RouteMap(
                  pickup: party.place,
                  to: null,
                  radiusM: 0,
                  me: null,
                  parties: const [],
                  height: 160,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.https('www.google.com', '/maps/search/', {
                      'api': '1',
                      'query': '${party.place.lat},${party.place.lng}',
                    }),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Open in Maps'),
                ),
              ),
              const SizedBox(height: 8),
              if (onBoard) ...[
                Ticking(
                  builder: (_) {
                    final expired =
                        DateTime.now().toUtc().difference(party.leavesAt) >=
                        const Duration(minutes: 5);
                    final left = minutesUntil(party.leavesAt);
                    return Text(
                      expired
                          ? 'Your party is off the board. Tap Wait 3 min to '
                                'show it again.'
                          : left == 0
                          ? 'Time to leave. Tap Wait 3 min to stay on the '
                                'board.'
                          : 'On the board until ${clock(party.leavesAt)} '
                                '($left min).',
                      style: text.bodyMedium,
                    );
                  },
                ),
                const SizedBox(height: 6),
              ],
              Text(
                alone
                    ? 'Nobody has joined yet. You can still start.'
                    : 'Find your party at the pickup.',
                style: text.titleMedium,
              ),
              const SizedBox(height: 16),
              // Once there is a ride, its number is the first thing to see.
              if (detail.ridePlate != null) ...[
                VehicleCard(detail: detail),
                const SizedBox(height: 16),
              ],
              if (!alone) ...[
                MeetRings(detail: detail),
                const SizedBox(height: 16),
              ],
              _SpotCard(detail: detail),
              const SizedBox(height: 16),
              for (final r in detail.requests) ...[
                RequestRow(key: ValueKey(r.id), member: r),
                const SizedBox(height: 8),
              ],
              Text('Then to ${party.dropLabel}', style: text.titleLarge),
              FareLine(detail: detail),
              const SizedBox(height: 16),
              if (detail.ridePlate == null) ...[
                VehicleCard(detail: detail),
                const SizedBox(height: 16),
              ],
              for (final m in detail.members)
                MemberRow(
                  key: ValueKey(m.id),
                  member: m,
                  status: m.status == MemberStatus.here
                      ? 'Here, fine with the fare'
                      : null,
                  actions: [
                    if (!m.isMe)
                      ActionButton(
                        label: 'Find',
                        outlined: true,
                        onPressed: () async {
                          await client.party.find(party.id, m.id);
                          if (context.mounted) {
                            showMessage(
                              context,
                              "${m.shownName}'s phone is flashing.",
                            );
                          }
                        },
                      ),
                  ],
                ),
              const SizedBox(height: 20),
              if (me.isLeader) ...[
                for (final m in detail.members)
                  if (!m.isLeader && m.status != MemberStatus.here)
                    TextButton(
                      onPressed: () => _confirmLeaveBehind(context, m),
                      child: Text('Go without ${m.shownName}'),
                    ),
                const SizedBox(height: 16),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => push(context, ChatScreen(party: party)),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Chat'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => push(context, DriverScreen(area: area)),
                    icon: const Icon(Icons.translate),
                    label: const Text('Talk to driver'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showShareTrip(context, party.id),
                    icon: const Icon(Icons.shield_outlined),
                    label: const Text('Share trip'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLeaveBehind(BuildContext context, PublicMember m) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Go without ${m.shownName}?'),
          content: const Text(
            'Your shares go up. If they are late, it counts as a no-show.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keep waiting'),
            ),
            ActionButton(
              label: 'Go without them',
              onPressed: () async {
                final close = closerOf(context);
                await client.party.leaveBehind(m.id);
                close();
              },
            ),
          ],
        ),
      );
}

/// The ways to hold the phone up, named after the colour the party shares.
class _SpotCard extends ConsumerWidget {
  const _SpotCard({required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final go = goColorOf(detail);
    final torchAvailable = ref.watch(torchAvailableProvider).value ?? false;
    final modes = [
      for (final m in SpotMode.values)
        if (m != SpotMode.flashlight || torchAvailable) m,
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HuddleColors.panel,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: HuddleColors.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: go.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: HuddleColors.ink, width: 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your party colour is ${go.name.toLowerCase()}',
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pick one and hold your phone up.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in modes)
                ActionChip(
                  avatar: Icon(m.icon, size: 18, color: HuddleColors.ink),
                  label: Text(m.label),
                  onPressed: () =>
                      push(context, SpotScreen(detail: detail, mode: m)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
