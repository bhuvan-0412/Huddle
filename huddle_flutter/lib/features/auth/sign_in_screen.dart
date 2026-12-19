import 'package:flutter/services.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/rings.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    await client.phoneAuth.requestCode(_phone.text);
    setState(() => _codeSent = true);
  }

  Future<void> _verify() async {
    final auth = await client.phoneAuth.verifyCode(_phone.text, _code.text);
    await client.auth.updateSignedInUser(auth);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: HuddleMark(),
              ),
              const SizedBox(height: 28),
              Text('Huddle', style: text.displaySmall),
              const SizedBox(height: 12),
              Text(
                'Same pickup. Same drop. Shared ride.',
                style: text.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Find people going your way. Split the fare.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _phone,
                readOnly: _codeSent,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  prefixText: '+91 ',
                ),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Code',
                    helperText: 'Demo code: 1234',
                    helperStyle: TextStyle(color: HuddleColors.ink),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ActionButton(
                label: _codeSent ? 'Sign in' : 'Get a code',
                onPressed: _codeSent ? _verify : _requestCode,
              ),
              if (_codeSent)
                TextButton(
                  onPressed: () => setState(() {
                    _codeSent = false;
                    _code.clear();
                  }),
                  child: const Text('Change number'),
                ),
              const SizedBox(height: 24),
              Text(
                'Riders never see your number.',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
