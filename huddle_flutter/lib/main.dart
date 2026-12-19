import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'core/material.dart';
import 'core/theme.dart';
import 'features/auth/profile_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/home/big_board_screen.dart';
import 'features/home/shell.dart';
import 'features/party/party_screen.dart';
import 'providers/live.dart';
import 'providers/party.dart';
import 'providers/session.dart';
import 'widgets/common.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  // Failures show a "Try again" button instead of retrying out of sight.
  runApp(ProviderScope(retry: (_, _) => null, child: const HuddleApp()));
}

class HuddleApp extends StatelessWidget {
  const HuddleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Huddle',
    debugShowCheckedModeBanner: false,
    theme: huddleTheme(),
    home: const Gate(),
    builder: (_, child) => Consumer(
      // Above every screen, so it shows even with the chat open.
      builder: (_, ref, _) {
        final lookedForBy = ref.watch(lookedForProvider);
        return Stack(
          children: [
            WithConnectionNotice(link: liveLink, child: child!),
            if (lookedForBy != null)
              Positioned.fill(child: FoundMe(lookedForBy)),
          ],
        );
      },
    ),
  );
}

/// Says when updates have stopped. They catch up by themselves.
class WithConnectionNotice extends StatelessWidget {
  const WithConnectionNotice({
    super.key,
    required this.link,
    required this.child,
  });

  final ValueListenable<bool> link;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: link,
    child: child,
    builder: (context, down, child) => Column(
      children: [
        if (down)
          Semantics(
            liveRegion: true,
            child: Material(
              color: HuddleColors.red,
              child: SafeArea(
                bottom: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Text(
                    'Connection lost. Reconnecting…',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium!.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('app'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: down,
            child: child!,
          ),
        ),
      ],
    ),
  );
}

/// Shows the one screen that fits: sign in, finish signing up, the party this
/// person is in, or the board.
class Gate extends ConsumerWidget {
  const Gate({super.key});

  /// Identifies the party and its stage. Open and full are the same stage.
  static (int?, PartyStatus?) _stage(AsyncValue<PartyDetail?> party) {
    final status = party.value?.party.status;
    return (
      party.value?.party.id,
      status == PartyStatus.full ? PartyStatus.open : status,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(noticeProvider, (_, notice) {
      if (notice != null) showMessage(context, notice.text);
    });
    // Anything opened on top belongs to the stage that just ended.
    void backToStart() =>
        Navigator.of(context).popUntil((route) => route.isFirst);
    ref.listen(signedInProvider, (_, _) => backToStart());
    ref.listen(partyProvider.select(_stage), (_, _) {
      backToStart();
      ref.read(awayProvider.notifier).go(false);
    });

    if (!ref.watch(signedInProvider)) return const SignInScreen();
    return switch (ref.watch(profileProvider)) {
      AsyncValue(value: final profile?) when !profile.complete => ProfileScreen(
        profile: profile,
      ),
      AsyncValue(hasValue: true)
          when Uri.base.queryParameters.containsKey('board') =>
        const BigBoardScreen(),
      AsyncValue(hasValue: true) => switch (ref.watch(partyProvider)) {
        AsyncValue(value: final party?) when !ref.watch(awayProvider) =>
          PartyScreen(detail: party),
        AsyncValue(hasValue: true) => const Shell(),
        AsyncValue(:final error?) => _Problem(
          error,
          () => ref.invalidate(partyProvider),
        ),
        _ => const _Opening(),
      },
      AsyncValue(:final error?) => _Problem(
        error,
        () => ref.invalidate(profileProvider),
      ),
      _ => const _Opening(),
    };
  }
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(child: PhoneWidth(child: LoadingRows())),
  );
}

class _Problem extends StatelessWidget {
  const _Problem(this.error, this.retry);

  final Object error;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PhoneWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StateMessage.error(error, retry),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextButton(
                onPressed: () => client.auth.signOutDevice(),
                child: const Text('Sign out'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
