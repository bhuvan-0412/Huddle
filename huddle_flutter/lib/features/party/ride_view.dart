import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import '../../widgets/journey_bar.dart';
import '../home/route_map.dart';
import '../voice/driver_screen.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'ride_links.dart';
import 'vehicle_card.dart';

/// On the way: the route, the driver, the trip link, then the drop.
class RideView extends StatelessWidget {
  const RideView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final leader = detail.me.isLeader;
    return Scaffold(
      bottomNavigationBar: leader
          ? BottomActions(
              children: [
                ActionButton(
                  label: "We're at the drop",
                  onPressed: () => client.party.finish(party.id),
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const JourneyBar(step: JourneyStep.ride),
              if (party.practice) ...[
                const SizedBox(height: 12),
                const PracticeBanner(),
              ],
              const SizedBox(height: 20),
              Text(
                'On the way to ${party.dropLabel}',
                style: text.displaySmall,
              ),
              const SizedBox(height: 16),
              if (party.dropLat != null && party.dropLng != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: RouteMap(
                    pickup: party.place,
                    to: (
                      landmark: party.area,
                      lat: party.dropLat!,
                      lng: party.dropLng!,
                      name: party.dropLabel,
                    ),
                    radiusM: 0,
                    me: null,
                    parties: const [],
                    height: 200,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              VehicleCard(detail: detail),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
                decoration: BoxDecoration(
                  color: HuddleColors.lilac,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: FareLine(detail: detail),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        push(context, DriverScreen(area: party.area)),
                    icon: const Icon(Icons.translate),
                    label: const Text('Talk to driver'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showShareTrip(context, party.id),
                    icon: const Icon(Icons.shield_outlined),
                    label: const Text('Share trip'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => push(context, ChatScreen(party: party)),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Chat'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              for (final m in detail.members)
                MemberRow(
                  key: ValueKey(m.id),
                  member: m,
                  status: m.status == MemberStatus.reached
                      ? 'Reached'
                      : 'On the way',
                ),
              const SizedBox(height: 16),
              Text(
                leader
                    ? "Tap We're at the drop when you get there. Everyone then "
                          'sees who to pay.'
                    : '${party.leaderName} ends the ride at the drop. Then you '
                          'see who pays whom.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 12),
              ReachedButton(detail: detail, outlined: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says this person has reached their destination, which also ends their
/// shared trip.
class ReachedButton extends StatelessWidget {
  const ReachedButton({
    super.key,
    required this.detail,
    this.outlined = false,
  });

  final PartyDetail detail;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final reached = detail.me.status == MemberStatus.reached;
    return ActionButton(
      label: reached ? "You've reached" : "I've reached",
      icon: reached ? Icons.check : null,
      outlined: outlined,
      onPressed: reached ? null : () => client.party.reached(detail.party.id),
    );
  }
}
