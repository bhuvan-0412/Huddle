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
  const FareLine({super.key, required this.detail, this.readOnly = false});

  final PartyDetail detail;

  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final waiting = detail.me.status == MemberStatus.requested;
    final people = detail.members.length + (waiting ? 1 : 0);
    final share = party.quotedFare * 100 / people;
    final canChangeFare =
        detail.me.isLeader &&
        !readOnly &&
        (party.status == PartyStatus.open ||
            party.status == PartyStatus.full ||
            party.status == PartyStatus.going);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            people == 1
                ? '${rupees(party.quotedFare)}, split equally'
                : '${rupees(share.ceil() / 100)} each of '
                      '${rupees(party.quotedFare)}',
            style: text.titleMedium,
          ),
        ),
        if (canChangeFare)
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => changeFare(context, detail),
                child: const Text('Change fare'),
              ),
            ),
          ),
        if (party.dropLat != null && party.dropLng != null)
          IconButton(
            tooltip: 'See the drop on the map',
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
    hint: 'For the whole ride. Your party is told.',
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
