import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/board.dart';
import '../../providers/groups.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/pickup_sheet.dart';
import 'going_where.dart';

/// Opens a code for many people leaving one spot, such as a classroom.
class NewGroupScreen extends ConsumerStatefulWidget {
  const NewGroupScreen({super.key});

  @override
  ConsumerState<NewGroupScreen> createState() => _NewGroupScreenState();
}

class _NewGroupScreenState extends ConsumerState<NewGroupScreen> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final navigator = Navigator.of(context);
    var from = await ref.read(pickupProvider.future);
    if (from == null && mounted) {
      await showPickupSheet(context, ref);
      from = await ref.read(pickupProvider.future);
    }
    if (from == null) return;
    final Place group;
    try {
      group = await client.party.createGroup(
        name: _name.text.trim(),
        lat: from.lat,
        lng: from.lng,
      );
    } on HuddleException catch (error) {
      if (mounted) setState(() => _error = error.message);
      return;
    }
    ref.invalidate(myGroupsProvider);
    ref.read(pickupIdProvider.notifier).choose(group.id!);
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => GroupScreen(group: group)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = ref.watch(pickupProvider).value;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PhoneBar(title: const Text('Group huddle')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Leaving together?', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'One code for a class, office or event.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _name,
              maxLength: 40,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'Group name',
                hintText: 'Classroom 204, 5 pm',
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 8),
            Section(
              title: 'Pickup',
              children: [
                TripRow(
                  icon: Icons.trip_origin,
                  label: 'From',
                  value: place?.name ?? 'Choose a pickup',
                  empty: place == null,
                  onTap: () => showPickupSheet(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ActionButton(
              label: 'Create the code',
              icon: Icons.qr_code_2,
              onPressed: _name.text.trim().length < 3 ? null : _create,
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

  /// The group as it was when this screen opened.
  final Place group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final id = this.group.id!;
    final group = ref.watch(groupPlaceProvider(id)).value ?? this.group;
    final ended = hasEnded(group);
    final board = ref.watch(boardProvider(id)).value;
    final parties = board?.parties ?? [];
    final seated = parties.fold(0, (sum, p) => sum + p.seatsTaken);
    final watching = board?.watching;
    final link = ref.watch(joinLinkProvider(id));
    final code = group.code;
    Widget line(String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(value, style: text.bodyLarge, textAlign: TextAlign.center),
    );
    return Scaffold(
      appBar: PhoneBar(title: Text(group.name)),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            if (ended)
              const StateMessage(
                title: 'This group has ended',
                body: 'Create a new group to leave together.',
              )
            else ...[
              if (link.hasError)
                StateMessage.error(
                  link.error!,
                  () => ref.invalidate(joinLinkProvider(id)),
                )
              else
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: SizedBox.square(
                      dimension: 220,
                      child: link.value == null
                          ? const Center(child: CircularProgressIndicator())
                          : QrImageView(
                              data: link.value!,
                              padding: EdgeInsets.zero,
                              semanticsLabel: 'Code that opens ${group.name}',
                            ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              if (code != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            readableCode(code),
                            // Read out letter by letter.
                            semanticsLabel:
                                'Group code ${code.split('').join(' ')}',
                            style: text.headlineMedium!.copyWith(
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy the code',
                        icon: const Icon(Icons.copy),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: readableCode(code)),
                          );
                          if (context.mounted) {
                            showMessage(context, 'Code copied.');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              line(
                [
                  'Scan or type to join',
                  if (group.closesAt != null)
                    'open until ${clock(group.closesAt!)}',
                ].join(', '),
              ),
              line(
                [
                  if (watching != null)
                    watching == 1 ? 'Just you here now' : '$watching here now',
                  if (parties.isNotEmpty)
                    '$seated in ${parties.length} '
                        '${parties.length == 1 ? 'party' : 'parties'}',
                ].join(', '),
              ),
              const SizedBox(height: 16),
              GoingWhere(placeId: id),
              for (final p in parties) BoardRow(key: ValueKey(p.id), party: p),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          if (ended)
            FilledButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const NewGroupScreen()),
              ),
              child: const Text('Create a new group'),
            )
          else ...[
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final link = await ref.read(joinLinkProvider(id).future);
                  await SharePlus.instance.share(
                    ShareParams(text: 'Join ${group.name} on Huddle: $link'),
                  );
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
        ],
      ),
    );
  }
}
