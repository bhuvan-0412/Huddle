import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/party/chat_panel.dart';
import 'package:huddle/features/voice/driver_screen.dart';
import 'package:huddle/providers/party.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle_client/huddle_client.dart';

class _English extends ProfileNotifier {
  @override
  Future<MyProfile> build() async => MyProfile(
    phone: '+919999999999',
    displayName: 'Sana',
    username: 'sana',
    showUsername: false,
    gender: Gender.female,
    language: AppLanguage.en,
    emergencyContact: '',
    womenOnlyPaused: false,
    complete: true,
  );
}

ChatLine _line(int id, String text, {bool mine = false}) => ChatLine(
  id: id,
  memberId: mine ? 1 : 2,
  senderName: 'Ravi',
  isMine: mine,
  text: text,
  createdAt: DateTime.utc(2026, 12, 20),
);

void main() {
  for (final ready in [true, false]) {
    testWidgets('Only foreign messages offer Translate (ready: $ready)', (
      tester,
    ) async {
      final asked = <String>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileProvider.overrideWith(_English.new),
            canTranslateProvider.overrideWith((_) async => ready),
            quickRepliesProvider.overrideWith((_) async => const []),
            chatProvider(1).overrideWith(
              (_) async => [
                _line(1, 'I am here'),
                _line(2, 'నేను వస్తున్నాను'),
                _line(3, 'मैं आ रहा हूँ', mine: true),
              ],
            ),
            chatTranslatorProvider.overrideWithValue((text, language) async {
              asked.add(text);
              return VoiceClip(text: 'I am coming', language: language);
            }),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: const Scaffold(body: ChatPanel(partyId: 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      if (!ready) {
        expect(find.text('Translate'), findsNothing);
        return;
      }
      await tester.tap(find.text('Translate'));
      await tester.pumpAndSettle();
      expect(asked, ['నేను వస్తున్నాను']);
      expect(find.text('I am coming'), findsOneWidget);
      expect(find.byTooltip('Listen'), findsOneWidget);
    });
  }
}
