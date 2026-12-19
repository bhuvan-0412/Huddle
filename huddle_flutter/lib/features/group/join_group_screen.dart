import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/groups.dart';
import '../../providers/places.dart';
import '../../widgets/common.dart';
import 'group_screen.dart';

/// Join a group by its code, go back to one, or make a new one.
class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final navigator = Navigator.of(context);
    if (groupCodeFrom(_code.text).length != 8) {
      setState(() => _error = 'A group code has 8 letters and numbers.');
      return;
    }
    setState(() => _error = null);
    try {
      await openGroup(ref, _code.text);
      navigator.pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PhoneBar(title: const Text('Group huddle')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Join a group', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              "Point your phone's camera at the QR, or type the code under it.",
              style: text.bodyLarge,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _code,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _join(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Group code',
                hintText: 'ABCD-EFGH',
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 16),
            ActionButton(label: 'Join', onPressed: _join),
            const SizedBox(height: 28),
            YourGroups(onOpen: () => Navigator.of(context).pop()),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const NewGroupScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Create a group'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Open groups to go back to. Takes no room when there are none.
class YourGroups extends ConsumerWidget {
  const YourGroups({super.key, this.onOpen});

  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(myGroupsProvider).value ?? const <Place>[];
    if (groups.isEmpty) return const SizedBox.shrink();
    return Section(
      title: 'Your groups',
      children: [
        for (final g in groups)
          ListTile(
            minTileHeight: 56,
            leading: const Icon(Icons.groups, color: HuddleColors.ink),
            title: Text(g.name),
            subtitle: g.closesAt == null
                ? null
                : Text('Open until ${clock(g.closesAt!)}'),
            onTap: () {
              ref.read(pickupIdProvider.notifier).choose(g.id!);
              onOpen?.call();
            },
          ),
      ],
    );
  }
}
