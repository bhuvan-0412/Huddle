import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/board.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';

/// Opens a code for many people leaving one spot, such as a classroom.
class NewGroupScreen extends ConsumerStatefulWidget {
  const NewGroupScreen({super.key});

  @override
  ConsumerState<NewGroupScreen> createState() => _NewGroupScreenState();
}

class _NewGroupScreenState extends ConsumerState<NewGroupScreen> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final navigator = Navigator.of(context);
    final from = await ref.read(pickupProvider.future);
    final group = await client.party.createGroup(
      name: _name.text,
      lat: from.lat,
      lng: from.lng,
    );
    ref.read(pickupIdProvider.notifier).choose(group.id!);
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => GroupScreen(group: group)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Group huddle')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Many people leaving together?', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Show one code to the whole class, office or event. Everyone '
              'scans it and says where they are going. Huddle shows each '
              'person the parties that fit, or lets them create one.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _name,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Group name',
                hintText: 'Classroom 204, 5 pm',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Leaving from ${ref.watch(pickupProvider).value?.name ?? ''}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 20),
            ActionButton(
              label: 'Create the code',
              icon: Icons.qr_code_2,
              onPressed: _create,
            ),
          ],
        ),
      ),
    );
  }
}

/// The group's code, with its parties filling up underneath.
class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key, required this.group});

  final Place group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final board = ref.watch(boardProvider(group.id!)).value;
    final parties = board?.parties ?? [];
    final seated = parties.fold(0, (sum, p) => sum + p.seatsTaken);
    final watching = board?.watching;
    final link = ref.watch(joinLinkProvider(group.id!)).value;
    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: SizedBox.square(
                  dimension: 250,
                  child: link == null
                      ? null
                      : QrImageView(
                          data: link,
                          padding: EdgeInsets.zero,
                          semanticsLabel: 'Code that opens ${group.name}',
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Scan to join',
              style: text.headlineMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              [
                if (watching != null)
                  watching == 1 ? 'Just you here now' : '$watching here now',
                if (parties.isNotEmpty)
                  '$seated in ${parties.length} '
                      '${parties.length == 1 ? 'party' : 'parties'}',
              ].join(', '),
              style: text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            for (final p in parties) BoardRow(key: ValueKey(p.id), party: p),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              try {
                final link = await ref.read(
                  joinLinkProvider(group.id!).future,
                );
                await SharePlus.instance.share(ShareParams(text: link));
              } catch (error) {
                if (context.mounted) showMessage(context, messageOf(error));
              }
            },
            icon: const Icon(Icons.share_outlined),
            label: const Text('Send link'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Find my party'),
          ),
        ],
      ),
    );
  }
}
