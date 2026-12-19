import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/chat.dart';
import '../business/errors.dart';
import '../business/live.dart';
import '../business/party_rules.dart';
import '../business/phrasebook.dart' as phrasebook;
import '../generated/protocol.dart';

/// Party chat, for members only. Each person reads it in their own language.
class ChatEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<void> send(Session session, int partyId, String text) async {
    final me = await requireProfile(session);
    final member = await requireMember(session, partyId, me);
    final message = text.trim();
    if (message.isEmpty) return;
    if (message.length > 500) fail('Keep messages under 500 characters.');
    final party = (await Party.db.findById(session, partyId))!;
    if (!activeParty.contains(party.status)) fail('This party has ended.');
    await postMessage(session, party, member, message);
    if (phrasebook.lookUpPhrase(message) == phrasebook.runningLate &&
        member.status == MemberStatus.joined) {
      await _runLate(session, party, member);
    }
  }

  Future<void> _runLate(
    Session session,
    Party party,
    PartyMember member,
  ) async {
    final now = DateTime.now().toUtc();
    final due = member.etaAt.isAfter(now) ? member.etaAt : now;
    await PartyMember.db.updateRow(
      session,
      member.copyWith(
        etaAt: due.add(const Duration(minutes: phrasebook.lateMinutes)),
      ),
      columns: (t) => [t.etaAt],
    );
    await broadcast(
      session,
      party,
      PartyEventType.etaChanged,
      memberId: member.id,
    );
  }

  /// The latest messages, oldest first.
  Future<List<ChatLine>> list(Session session, int partyId) async {
    final me = await requireProfile(session);
    final mine = await requireMember(session, partyId, me);
    final messages = await ChatMessage.db.find(
      session,
      where: (t) => t.partyId.equals(partyId),
      orderBy: (t) => t.id.desc(),
      limit: 100,
    );
    final everyone = await membersOf(
      session,
      partyId,
      status: {...seated, MemberStatus.left, MemberStatus.noShow},
    );
    final hidden = {
      for (final b in await Block.db.find(
        session,
        where: (t) => t.blockerId.equals(me.id!),
      ))
        b.blockedId,
    };
    final silenced = {
      for (final m in everyone)
        if (hidden.contains(m.profileId)) m.id,
    };
    final names = {
      for (final m in everyone)
        m.id!: [m.profile!.shownName, ?m.riderName].join(', for '),
    };

    ChatLine lineFor(ChatMessage m) {
      final isMine = m.memberId == mine.id;
      final translated = isMine || m.language == me.language
          ? null
          : m.translations[me.language?.name];
      return ChatLine(
        id: m.id!,
        memberId: m.memberId,
        senderName: names[m.memberId],
        isMine: isMine,
        text: translated ?? m.text,
        original: m.memberId == null || translated == null ? null : m.text,
        createdAt: m.createdAt,
      );
    }

    return [
      for (final m in messages.reversed)
        if (m.memberId == null || !silenced.contains(m.memberId)) lineFor(m),
    ];
  }

  /// One-tap messages in the caller's language.
  Future<List<String>> quickReplies(Session session) async {
    final me = await requireProfile(session);
    return [for (final p in phrasebook.quickReplies) p[me.language]!];
  }
}
