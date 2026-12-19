import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';

/// Finishes sign-up, and edits the profile later.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _contact = TextEditingController(
    text: widget.profile.emergencyContact.replaceFirst('+91', ''),
  );
  late bool _showUsername = widget.profile.showUsername;
  late Gender? _gender = widget.profile.gender;
  late AppLanguage _language = widget.profile.language ?? AppLanguage.en;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final gender = _gender;
    if (gender == null) {
      throw HuddleException(message: 'Choose an option for gender.');
    }
    final navigator = Navigator.of(context);
    final notifier = ref.read(profileProvider.notifier);
    final wasEditing = widget.profile.complete;
    final saved = await client.profile.save(
      displayName: _name.text,
      showUsername: _showUsername,
      gender: gender,
      language: _language,
      emergencyContact: _contact.text,
    );
    notifier.set(saved);
    if (wasEditing) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.profile.complete;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Your profile' : 'About you')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Field(
              label: 'What others see',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton(
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Text(widget.profile.username),
                      ),
                      const ButtonSegment(value: false, label: Text('My name')),
                    ],
                    selected: {_showUsername},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setState(() => _showUsername = s.first),
                  ),
                  if (!_showUsername) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                  ],
                ],
              ),
            ),
            Field(
              label: 'Gender',
              hint:
                  'Never shown. It decides who sees women-only parties. People '
                  'choose it themselves for now; ID checks come later.',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (value, label) in const [
                    (Gender.female, 'Female'),
                    (Gender.male, 'Male'),
                    (Gender.other, 'Other or prefer not to say'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _gender == value,
                      onSelected: (_) => setState(() => _gender = value),
                    ),
                ],
              ),
            ),
            Field(
              label: 'Your language',
              hint: 'For quick replies and talking to the driver.',
              child: Wrap(
                spacing: 8,
                children: [
                  for (final l in AppLanguage.values)
                    ChoiceChip(
                      label: Text(languageName(l)),
                      selected: _language == l,
                      onSelected: (_) => setState(() => _language = l),
                    ),
                ],
              ),
            ),
            Field(
              label: 'Emergency contact',
              hint:
                  'Only you see this. You can text them your trip in one tap.',
              child: TextField(
                controller: _contact,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Their mobile number',
                  prefixText: '+91 ',
                ),
              ),
            ),
            ActionButton(
              label: editing ? 'Save' : 'Start using Huddle',
              onPressed: _save,
            ),
            if (editing) ...[
              const SizedBox(height: 32),
              Text('Blocked people', style: text.titleMedium),
              const _Blocked(),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => client.auth.signOutDevice(),
                child: const Text('Sign out'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Blocked extends ConsumerWidget {
  const _Blocked();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(blockedProvider)) {
        AsyncValue(value: final people?) when people.isEmpty => Text(
          'Nobody. You can block or report someone from a party.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        AsyncValue(value: final people?) => Column(
          children: [
            for (final person in people)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(person.shownName),
                trailing: TextButton(
                  onPressed: () async {
                    try {
                      await client.safety.unblock(person.id);
                      ref.invalidate(blockedProvider);
                    } catch (error) {
                      if (context.mounted) {
                        showMessage(context, messageOf(error));
                      }
                    }
                  },
                  child: const Text('Unblock'),
                ),
              ),
          ],
        ),
        AsyncValue(:final error?) => Text(messageOf(error)),
        _ => const LinearProgressIndicator(),
      };
}
