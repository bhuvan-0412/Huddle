import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../core/material.dart';
import '../providers/rider.dart';
import '../providers/session.dart';
import 'common.dart';

/// Asks who the seat is for: this person, or a friend or family member.
Future<void> showRiderSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _RiderSheet(),
);

/// Shows who the seat is for, and opens the choice.
class RiderRow extends ConsumerWidget {
  const RiderRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TripRow(
    icon: Icons.person_outline,
    label: 'Riding',
    value: ref.watch(riderProvider)?.name ?? 'Me',
    onTap: () => showRiderSheet(context),
  );
}

class _RiderSheet extends ConsumerStatefulWidget {
  const _RiderSheet();

  @override
  ConsumerState<_RiderSheet> createState() => _RiderSheetState();
}

class _RiderSheetState extends ConsumerState<_RiderSheet> {
  late final _was = ref.read(riderProvider);
  late final _name = TextEditingController(text: _was?.name);
  late bool _other = _was != null;
  late Gender? _gender = _was?.gender;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final gender = _gender;
    if (_other && (name.isEmpty || gender == null)) {
      setState(() => _error = 'Add their name and gender.');
      return;
    }
    ref
        .read(riderProvider.notifier)
        .set(_other ? Rider(name: name, gender: gender!) : null);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mine = ref.watch(profileProvider).value?.gender;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Who's riding?", style: text.titleLarge),
            const SizedBox(height: 12),
            NameChoice(
              title: 'Me',
              selected: !_other,
              onTap: () => setState(() => _other = false),
            ),
            const SizedBox(height: 10),
            NameChoice(
              title: 'Someone else',
              subtitle: 'One seat, for a friend or family.',
              selected: _other,
              onTap: () => setState(() => _other = true),
              child: !_other
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _name,
                          maxLength: 30,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setState(() => _error = null),
                          decoration: const InputDecoration(
                            labelText: 'Their name',
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (value, label) in const [
                              (Gender.female, 'Female'),
                              (Gender.male, 'Male'),
                              (Gender.other, 'Other'),
                            ])
                              ChoiceChip(
                                label: Text(label),
                                selected: _gender == value,
                                onSelected: (_) => setState(() {
                                  _gender = value;
                                  _error = null;
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _gender == Gender.female || mine == Gender.female
                              ? 'Riders see their name and yours. Women-only '
                                    'leaders approve booked seats.'
                              : 'Riders see their name and yours.',
                          style: text.bodySmall,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _error!,
                            style: text.bodySmall!.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Done')),
          ],
        ),
      ),
    );
  }
}
