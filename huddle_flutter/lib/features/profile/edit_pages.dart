import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';

Future<bool> _confirmDiscard(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave without saving?'),
        content: const Text('Your changes on this page will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    ) ??
    false;

class _EditScaffold extends StatelessWidget {
  const _EditScaffold({
    required this.title,
    required this.dirty,
    required this.children,
  });

  final String title;
  final bool dirty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final leave = await _confirmDiscard(context);
      if (leave && context.mounted) Navigator.of(context).pop();
    },
    child: Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: children,
        ),
      ),
    ),
  );
}

class NicknamePage extends ConsumerStatefulWidget {
  const NicknamePage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<NicknamePage> createState() => _NicknamePageState();
}

class _NicknamePageState extends ConsumerState<NicknamePage> {
  late String _current = widget.profile.username;
  String? _error;

  Future<void> _regenerate() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.newNickname();
      ref.read(profileProvider.notifier).set(saved);
      setState(() => _current = saved.username);
      if (mounted) showMessage(context, 'Nickname updated.');
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Nickname')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(_current, style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Changing your nickname keeps your same ride track record. '
              'You cannot change it while in a party.',
              style: text.bodyMedium,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: text.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 20),
            ActionButton(
              label: 'Get a new nickname',
              onPressed: _regenerate,
            ),
          ],
        ),
      ),
    );
  }
}

class ShownNamePage extends ConsumerStatefulWidget {
  const ShownNamePage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<ShownNamePage> createState() => _ShownNamePageState();
}

class _ShownNamePageState extends ConsumerState<ShownNamePage> {
  late bool _showUsername = widget.profile.showUsername;
  late final _name = TextEditingController(text: widget.profile.displayName);
  String? _error;

  bool get _dirty =>
      _showUsername != widget.profile.showUsername ||
      _name.text.trim() != widget.profile.displayName;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_showUsername && _name.text.trim().isEmpty) {
      setState(() => _error = 'Enter your name.');
      return;
    }
    try {
      final saved = await client.profile.updateShownName(
        showUsername: _showUsername,
        displayName: _name.text,
      );
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Saved.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) => _EditScaffold(
    title: 'Show to others',
    dirty: _dirty,
    children: [
      SegmentedButton(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: true, label: Text(widget.profile.username)),
          const ButtonSegment(value: false, label: Text('My real name')),
        ],
        selected: {_showUsername},
        onSelectionChanged: (s) => setState(() {
          _showUsername = s.first;
          _error = null;
        }),
      ),
      const SizedBox(height: 12),
      if (!_showUsername) ...[
        Text(
          'Everyone in your party will see it.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: 'Real name',
            errorText: _error,
          ),
        ),
      ] else if (_error != null)
        Text(
          _error!,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      const SizedBox(height: 20),
      ActionButton(label: 'Save', onPressed: _save),
    ],
  );
}

class RealNamePage extends ConsumerStatefulWidget {
  const RealNamePage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<RealNamePage> createState() => _RealNamePageState();
}

class _RealNamePageState extends ConsumerState<RealNamePage> {
  late final _name = TextEditingController(text: widget.profile.displayName);
  String? _error;

  bool get _dirty => _name.text.trim() != widget.profile.displayName;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.updateDetails(displayName: _name.text);
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Name saved.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) => _EditScaffold(
    title: 'Name',
    dirty: _dirty,
    children: [
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(labelText: 'Name', errorText: _error),
      ),
      const SizedBox(height: 20),
      ActionButton(label: 'Save', onPressed: _save),
    ],
  );
}

class GenderPage extends ConsumerStatefulWidget {
  const GenderPage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<GenderPage> createState() => _GenderPageState();
}

class _GenderPageState extends ConsumerState<GenderPage> {
  late Gender? _gender = widget.profile.gender;
  String? _error;

  bool get _dirty => _gender != widget.profile.gender;

  Future<void> _save() async {
    final gender = _gender;
    if (gender == null) {
      setState(() => _error = 'Choose an option for gender.');
      return;
    }
    setState(() => _error = null);
    try {
      final saved = await client.profile.updateDetails(gender: gender);
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Gender saved.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) => _EditScaffold(
    title: 'Gender',
    dirty: _dirty,
    children: [
      Text(
        'Never shown. It decides who sees women-only parties.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 16),
      Wrap(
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
              onSelected: (_) => setState(() {
                _gender = value;
                _error = null;
              }),
            ),
        ],
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(
          _error!,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
      const SizedBox(height: 20),
      ActionButton(label: 'Save', onPressed: _save),
    ],
  );
}

class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  late AppLanguage _language = widget.profile.language ?? AppLanguage.en;
  String? _error;

  bool get _dirty => _language != (widget.profile.language ?? AppLanguage.en);

  Future<void> _save() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.updateDetails(language: _language);
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Language saved.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) => _EditScaffold(
    title: 'Language',
    dirty: _dirty,
    children: [
      Text(
        'For quick replies and talking to the driver.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final l in AppLanguage.values)
            ChoiceChip(
              label: Text(languageName(l)),
              selected: _language == l,
              onSelected: (_) => setState(() => _language = l),
            ),
        ],
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(
          _error!,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
      const SizedBox(height: 20),
      ActionButton(label: 'Save', onPressed: _save),
    ],
  );
}

class EmergencyContactPage extends ConsumerStatefulWidget {
  const EmergencyContactPage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<EmergencyContactPage> createState() =>
      _EmergencyContactPageState();
}

class _EmergencyContactPageState extends ConsumerState<EmergencyContactPage> {
  late final _initial = widget.profile.emergencyContact.replaceFirst('+91', '');
  late final _contact = TextEditingController(text: _initial);
  String? _error;

  bool get _dirty => _contact.text.trim() != _initial;

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.updateEmergencyContact(
        emergencyContact: _contact.text,
      );
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Emergency contact saved.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) => _EditScaffold(
    title: 'Emergency contact',
    dirty: _dirty,
    children: [
      Text(
        'You can text them your trip in one tap. Only you see this number.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _contact,
        keyboardType: TextInputType.phone,
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          labelText: 'Their mobile number',
          prefixText: '+91 ',
          errorText: _error,
        ),
      ),
      const SizedBox(height: 20),
      ActionButton(label: 'Save', onPressed: _save),
    ],
  );
}

class BlockedPeoplePage extends ConsumerWidget {
  const BlockedPeoplePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Blocked people')),
    body: PhoneWidth(
      child: switch (ref.watch(blockedProvider)) {
        AsyncValue(value: final people?) when people.isEmpty =>
          const StateMessage(
            title: 'Nobody blocked',
            body: 'You can block or report someone from a party.',
          ),
        AsyncValue(value: final people?) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
        AsyncValue(:final error?) => StateMessage.error(
          error,
          () => ref.invalidate(blockedProvider),
        ),
        _ => const LoadingRows(),
      },
    ),
  );
}

class EmailVerificationPage extends ConsumerStatefulWidget {
  const EmailVerificationPage({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<EmailVerificationPage> createState() =>
      _EmailVerificationPageState();
}

class _EmailVerificationPageState extends ConsumerState<EmailVerificationPage> {
  late final _email = TextEditingController(
    text: widget.profile.verifiedEmail ?? '',
  );
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _demoMode = false;
  int _cooldown = 0;
  Timer? _timer;
  String? _error;

  bool get _dirty =>
      !_codeSent &&
      _email.text.trim().toLowerCase() !=
          (widget.profile.verifiedEmail ?? '').toLowerCase();

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _sendCode() async {
    setState(() => _error = null);
    try {
      final isDemo = await client.profile.requestEmailCode(_email.text);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _demoMode = isDemo;
      });
      _startCooldown();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  Future<void> _verify() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.verifyEmailCode(
        _email.text,
        _code.text,
      );
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Email verified.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  Future<void> _remove() async {
    setState(() => _error = null);
    try {
      final saved = await client.profile.removeEmail();
      ref.read(profileProvider.notifier).set(saved);
      if (!mounted) return;
      showMessage(context, 'Email removed.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasVerified = widget.profile.verifiedEmail != null;
    return _EditScaffold(
      title: 'College or work email',
      dirty: _dirty,
      children: [
        Text(
          'An email verified badge does not prove identity or gender. Your '
          'address is never shown to other riders.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          onChanged: (_) => setState(() {
            _error = null;
            _codeSent = false;
          }),
          decoration: InputDecoration(
            labelText: 'College or work email',
            hintText: 'name@college.ac.in',
            errorText: !_codeSent ? _error : null,
          ),
        ),
        if (_codeSent) ...[
          const SizedBox(height: 16),
          if (_demoMode)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: HuddleColors.panel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HuddleColors.edge),
              ),
              child: Text(
                'Demo code: 123456. Real emails come later.',
                style: text.bodySmall,
              ),
            ),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: '6-digit code',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 12),
          ActionButton(label: 'Verify email', onPressed: _verify),
          const SizedBox(height: 8),
          ActionButton(
            label: _cooldown > 0
                ? 'Send a new code ($_cooldown s)'
                : 'Send a new code',
            outlined: true,
            onPressed: _cooldown > 0 ? null : _sendCode,
          ),
        ] else ...[
          const SizedBox(height: 20),
          ActionButton(label: 'Get a code', onPressed: _sendCode),
        ],
        if (hasVerified) ...[
          const SizedBox(height: 12),
          ActionButton(
            label: 'Remove email',
            outlined: true,
            onPressed: _remove,
          ),
        ],
      ],
    );
  }
}
