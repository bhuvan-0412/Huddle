import 'package:flutter/services.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'ride_links.dart';

/// The ride to look for, on every phone. Until there is one, how to get it.
class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final me = detail.me;
    final plate = detail.ridePlate;
    final vehicle = vehicleInText(party.vehicle);
    final payer = payerIn(detail);
    final pays = payer.isMe ? 'You pay' : '${payer.shownName} pays';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: HuddleColors.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plate != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    party.status == PartyStatus.riding
                        ? 'Your $vehicle ends in'
                        : 'Look for the $vehicle ending',
                    style: text.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                _Plate(plate),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$pays the driver. Everyone else pays '
              '${payer.isMe ? 'you' : 'them'} back at the drop.',
              style: text.bodyMedium,
            ),
            if (payer.isMe || me.isLeader)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => _askPlate(context, detail),
                child: Text(
                  payer.isMe ? 'Change the number' : 'I have another ride',
                ),
              ),
          ] else if (me.isLeader) ...[
            Text('Get one $vehicle for everyone', style: text.titleMedium),
            Text(
              'Book in another app, or stop one on the road.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final app in RideApp.values)
                  ActionButton(
                    label: app.label,
                    outlined: true,
                    onPressed: () => app.open(party),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _askPlate(context, detail),
                child: const Text('Add the number plate'),
              ),
            ),
          ] else ...[
            Text(
              '${party.leaderName} is getting the $vehicle',
              style: text.titleMedium,
            ),
            Text(
              'Its number shows here. Got one first? Add it, so nobody books '
              'twice.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _askPlate(context, detail),
              child: const Text('I got the ride'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Who pays the driver and is paid back.
PublicMember payerIn(PartyDetail detail) => detail.members.firstWhere(
  (m) => m.isPayer,
  orElse: () => detail.members.firstWhere(
    (m) => m.isLeader,
    orElse: () => detail.me,
  ),
);

class _Plate extends StatelessWidget {
  const _Plate(this.digits);

  final String digits;

  @override
  Widget build(BuildContext context) => Semantics(
    label: digits.split('').join(' '),
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
      decoration: BoxDecoration(
        color: HuddleColors.lilac,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HuddleColors.ink, width: 2),
      ),
      child: Text(
        digits,
        style: Theme.of(
          context,
        ).textTheme.displaySmall!.copyWith(letterSpacing: 4),
      ),
    ),
  );
}

Future<void> _askPlate(BuildContext context, PartyDetail detail) =>
    showDialog<void>(
      context: context,
      builder: (_) => _PlateDialog(
        partyId: detail.party.id,
        initial: payerIn(detail).isMe ? detail.ridePlate : null,
      ),
    );

class _PlateDialog extends StatefulWidget {
  const _PlateDialog({required this.partyId, this.initial});

  final int partyId;
  final String? initial;

  @override
  State<_PlateDialog> createState() => _PlateDialogState();
}

class _PlateDialogState extends State<_PlateDialog> {
  late final _plate = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await client.party.foundRide(widget.partyId, _plate.text);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Last 4 digits on the number plate'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _plate,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            style: Theme.of(
              context,
            ).textTheme.displaySmall!.copyWith(letterSpacing: 8),
            decoration: const InputDecoration(
              labelText: 'Number',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Everyone sees it. You pay the driver, and the others pay you '
            'back.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ActionButton(
        label: 'Show everyone',
        onPressed: _plate.text.length == 4 ? _save : null,
      ),
    ],
  );
}
