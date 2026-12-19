import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import 'edit_pages.dart';

final _profilePreviewProvider = FutureProvider.autoDispose<PublicMember>((ref) {
  ref.watch(profileProvider);
  return client.profile.preview();
});

/// Profile hub organised in clear sections: anonymous profile, private details,
/// verification, safety, and account.
class ProfileHubScreen extends ConsumerWidget {
  const ProfileHubScreen({super.key});

  String _genderLabel(Gender? g) => switch (g) {
    Gender.female => 'Female',
    Gender.male => 'Male',
    Gender.other => 'Other or prefer not to say',
    null => 'Not set',
  };

  Future<void> _confirmSignOut(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in with your phone number.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await client.auth.signOutDevice();
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final previewAsync = ref.watch(_profilePreviewProvider);
    final blockedCount = ref.watch(blockedProvider).value?.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Your profile')),
      body: PhoneWidth(
        child: switch (profileAsync) {
          AsyncValue(value: final profile?) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const _SectionHeader(
                title: 'Anonymous profile',
                subtitle: 'What other riders see.',
              ),
              _PreviewCard(
                profile: profile,
                preview: previewAsync.value,
              ),
              _HubGroup(
                children: [
                  _HubRow(
                    title: 'Nickname',
                    value: profile.username,
                    onTap: () => push(
                      context,
                      NicknamePage(profile: profile),
                    ),
                  ),
                  _HubRow(
                    title: 'Show to others',
                    value: profile.showUsername
                        ? 'Nickname (${profile.username})'
                        : 'My real name (${profile.displayName})',
                    onTap: () => push(
                      context,
                      ShownNamePage(profile: profile),
                    ),
                  ),
                ],
              ),
              const _SectionHeader(
                title: 'Private details',
                subtitle: 'Only you see this.',
              ),
              _HubGroup(
                children: [
                  _HubRow(
                    title: 'Name',
                    value: profile.displayName.isEmpty
                        ? 'Not added'
                        : profile.displayName,
                    subtitle: profile.showUsername
                        ? 'Only you see this'
                        : 'Shown to your party',
                    onTap: () => push(
                      context,
                      RealNamePage(profile: profile),
                    ),
                  ),
                  _HubRow(
                    title: 'Phone',
                    value: profile.phone,
                    onTap: null,
                  ),
                  _HubRow(
                    title: 'Gender',
                    value: _genderLabel(profile.gender),
                    subtitle:
                        'Never shown. It decides who sees women-only parties.',
                    onTap: () => push(
                      context,
                      GenderPage(profile: profile),
                    ),
                  ),
                  _HubRow(
                    title: 'Language',
                    value: profile.language == null
                        ? 'English'
                        : languageName(profile.language!),
                    onTap: () => push(
                      context,
                      LanguagePage(profile: profile),
                    ),
                  ),
                ],
              ),
              const _SectionHeader(title: 'Verification'),
              _HubGroup(
                children: [
                  _HubRow(
                    title: 'Phone',
                    value: profile.phone,
                    subtitle: 'Demo sign-in',
                    onTap: null,
                  ),
                  _HubRow(
                    title: 'College or work email',
                    value: profile.verifiedEmail != null
                        ? 'Email verified'
                        : 'Add',
                    subtitle: profile.verifiedEmail,
                    onTap: () => push(
                      context,
                      EmailVerificationPage(profile: profile),
                    ),
                  ),
                  const _HubRow(
                    title: 'Government ID',
                    value: 'Coming later',
                    subtitle:
                        'Huddle will use an approved service and will never '
                        'keep a photo or your ID number.',
                    onTap: null,
                  ),
                ],
              ),
              const _SectionHeader(title: 'Safety'),
              _HubGroup(
                children: [
                  _HubRow(
                    title: 'Emergency contact',
                    value: profile.emergencyContact.isEmpty
                        ? 'Not set'
                        : profile.emergencyContact,
                    subtitle: 'You can text them your trip in one tap.',
                    onTap: () => push(
                      context,
                      EmergencyContactPage(profile: profile),
                    ),
                  ),
                  _HubRow(
                    title: 'Blocked people',
                    value: blockedCount == null
                        ? 'View'
                        : blockedCount == 0
                        ? 'None'
                        : '$blockedCount blocked',
                    onTap: () => push(context, const BlockedPeoplePage()),
                  ),
                ],
              ),
              const _SectionHeader(title: 'Account'),
              _HubGroup(
                children: [
                  _HubRow(
                    title: 'Sign out',
                    value: '',
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ],
          ),
          AsyncValue(:final error?) => StateMessage.error(
            error,
            () => ref.invalidate(profileProvider),
          ),
          _ => const LoadingRows(),
        },
      ),
    );
  }
}

/// Shows only what other riders see: name, badge, and real history counts.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.profile, required this.preview});

  final MyProfile profile;
  final PublicMember? preview;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shownName = profile.showUsername
        ? profile.username
        : (profile.displayName.isEmpty
              ? profile.username
              : profile.displayName);
    final emailVerified = profile.verifiedEmail != null;
    final record = preview == null ? 'Loading record...' : historyOf(preview!);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: HuddleColors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HuddleColors.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(shownName, style: text.labelLarge),
              if (emailVerified) const EmailVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 2),
          Text(record, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          if (subtitle != null)
            Text(
              subtitle!,
              style: text.bodySmall!.copyWith(color: HuddleColors.muted),
            ),
        ],
      ),
    );
  }
}

class _HubGroup extends StatelessWidget {
  const _HubGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
      side: BorderSide(color: HuddleColors.edge),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          children[i],
        ],
      ],
    ),
  );
}

class _HubRow extends StatelessWidget {
  const _HubRow({
    required this.title,
    required this.value,
    this.subtitle,
    required this.onTap,
  });

  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackValue =
            value.isNotEmpty && (constraints.maxWidth < 360 || largeText);
        return InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(title, style: text.titleMedium),
                            ),
                            if (!stackValue && value.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              Text(
                                value,
                                textAlign: TextAlign.end,
                                style: text.bodyMedium!.copyWith(
                                  color: HuddleColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (stackValue) ...[
                          const SizedBox(height: 2),
                          Text(
                            value,
                            style: text.bodyMedium!.copyWith(
                              color: HuddleColors.muted,
                            ),
                          ),
                        ],
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: text.bodySmall!.copyWith(
                              color: HuddleColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, color: HuddleColors.muted),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
