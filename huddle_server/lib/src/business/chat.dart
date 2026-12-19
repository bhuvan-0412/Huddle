import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'live.dart';
import 'phrasebook.dart';

Map<String, String> _byName(Phrase phrase) => {
  for (final MapEntry(:key, :value) in phrase.entries) key.name: value,
};

/// Posts a Huddle notice, such as "Sana joined", into the party chat.
Future<void> postNotice(Session session, Party party, Phrase phrase) async {
  await ChatMessage.db.insertRow(
    session,
    ChatMessage(
      partyId: party.id!,
      text: phrase[AppLanguage.en]!,
      language: AppLanguage.en,
      translations: _byName(phrase),
    ),
  );
  await broadcast(session, party, PartyEventType.chat);
}

/// Saves and broadcasts a message. Quick replies arrive in each reader's
/// language; anything typed is shown as written.
Future<void> postMessage(
  Session session,
  Party party,
  PartyMember author,
  String text,
) async {
  final ready = lookUpPhrase(text);
  await ChatMessage.db.insertRow(
    session,
    ChatMessage(
      partyId: party.id!,
      memberId: author.id,
      text: text,
      language: languageOf(text),
      translations: ready == null ? {} : _byName(ready),
    ),
  );
  await broadcast(session, party, PartyEventType.chat, memberId: author.id);
}
