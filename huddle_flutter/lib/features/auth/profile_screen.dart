import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';

/// Short sign-up screen asking only for what is needed before using Huddle.
/// Later edits live in ProfileHubScreen.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _contact = TextEditingController(
    text: widget.profile.emergencyContact.replaceFirst('+91', ''),
  );
  late final _name = TextEditingController(text: widget.profile.displayName);
  bool _showUsername = false;
  String? _nameError;
  late Gender? _gender = widget.profile.gender;
  late AppLanguage _language = widget.profile.language ?? AppLanguage.en;
  String? _genderError;
  String? _contactError;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _nameError = null;
      _genderError = null;
      _contactError = null;
    });
    if (!_showUsername && _name.text.trim().isEmpty) {
      setState(() => _nameError = 'Enter your name, or choose the nickname.');
      return;
    }
    final gender = _gender;
    if (gender == null) {
      setState(() => _genderError = 'Choose an option for gender.');
      return;
    }
    final digits = _contact.text.replaceAll(RegExp(r'\D'), '');
    final normalised = digits.length == 12 && digits.startsWith('91')
        ? digits.substring(2)
        : digits;
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(normalised)) {
      setState(
        () => _contactError = 'Enter a 10-digit number.',
      );
      return;
    }
    final saved = await client.profile.save(
      displayName: _name.text,
      showUsername: _showUsername,
      gender: gender,
      language: _language,
      emergencyContact: _contact.text,
    );
    ref.read(profileProvider.notifier).set(saved);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PhoneBar(
        leading: IconButton(
          tooltip: 'Use a different number',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => client.auth.signOutDevice(),
        ),
        title: const Text('About you'),
      ),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Field(
              label: 'What other riders see',
              hint: 'Change it anytime.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NameChoice(
                    title: 'My name',
                    subtitle: 'Easier to spot you.',
                    selected: !_showUsername,
                    onTap: () => setState(() => _showUsername = false),
                    child: _showUsername
                        ? null
                        : TextField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            onChanged: (_) {
                              if (_nameError != null) {
                                setState(() => _nameError = null);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: 'Your name',
                              errorText: _nameError,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  NameChoice(
                    title: 'Nickname: ${widget.profile.username}',
                    subtitle: 'Hides your real name.',
                    selected: _showUsername,
                    onTap: () => setState(() {
                      _showUsername = true;
                      _nameError = null;
                    }),
                  ),
                ],
              ),
            ),
            Field(
              label: 'Gender',
              hint: 'Private. Used for women-only parties.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                            _genderError = null;
                          }),
                        ),
                    ],
                  ),
                  if (_genderError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _genderError!,
                      style: text.bodySmall!.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Field(
              label: 'Language',
              hint: 'For chat and drivers.',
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
              hint: 'Private. Text them your trip in one tap.',
              child: TextField(
                controller: _contact,
                keyboardType: TextInputType.phone,
                onChanged: (_) {
                  if (_contactError != null) {
                    setState(() => _contactError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Their mobile number',
                  prefixText: '+91 ',
                  errorText: _contactError,
                ),
              ),
            ),
            ActionButton(
              label: 'Start using Huddle',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
