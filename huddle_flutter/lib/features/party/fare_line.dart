import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../widgets/common.dart';
import '../find/pin_map_screen.dart';
import 'fare_dialog.dart';

/// Each person's share of the quote. The leader can change it and members can
/// look up the exact drop.
class FareLine extends StatelessWidget {
  const FareLine({super.key, required this.detail, this.color});

  final PartyDetail detail;

  /// Text colour on a coloured screen.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final waiting = detail.me.status == MemberStatus.requested;
    final people = detail.members.length + (waiting ? 1 : 0);
    final share = party.quotedFare * 100 / people;
    final style = TextButton.styleFrom(foregroundColor: color);
    return Row(
      children: [
        Expanded(
          child: Text(
            people == 1
                ? '${rupees(party.quotedFare)}, split equally'
                : '${rupees(share.ceil() / 100)} each of '
                      '${rupees(party.quotedFare)}',
            style: text.titleMedium!.copyWith(color: color),
          ),
        ),
        if (detail.me.isLeader)
          TextButton(
            style: style,
            onPressed: () => changeFare(context, detail),
            child: const Text('Change fare'),
          ),
        if (party.dropLat != null && party.dropLng != null)
          IconButton(
            tooltip: 'See the drop on the map',
            color: color,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => push(
              context,
              DropMapScreen(
                label: party.dropLabel,
                lat: party.dropLat!,
                lng: party.dropLng!,
              ),
            ),
          ),
      ],
    );
  }
}

/// Lets the leader correct the quote. Everyone in the party is told.
Future<void> changeFare(BuildContext context, PartyDetail detail) async {
  final fare = await askFare(
    context,
    title: 'Change the quoted fare',
    hint: 'For the whole ride. Everyone in the party is told.',
    action: 'Update',
    people: detail.members.length,
    initial: detail.party.quotedFare,
  );
  if (fare == null || fare == detail.party.quotedFare) return;
  try {
    await client.party.updateFare(detail.party.id, fare);
  } catch (error) {
    if (context.mounted) showMessage(context, messageOf(error));
  }
}
