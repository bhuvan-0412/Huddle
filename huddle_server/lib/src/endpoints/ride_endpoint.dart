import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/matching.dart';
import '../business/party_rules.dart';
import '../generated/protocol.dart';

/// The ride summary everyone gets together.
class RideEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<RideSummary> summary(Session session, int partyId) async {
    final me = await requireProfile(session);
    await requireMember(session, partyId, me);
    final party = (await Party.db.findById(session, partyId))!;
    if (party.status != PartyStatus.done) {
      fail('The summary opens when the ride is finished.');
    }
    final people = (await membersOf(session, partyId)).length;
    final share = equalShare(party.quotedFare, people);
    final started = party.startedAt;
    return RideSummary(
      people: people,
      fare: party.quotedFare,
      share: share,
      savedEach: party.quotedFare - share,
      minutes: started == null
          ? null
          : party.doneAt?.difference(started).inMinutes,
    );
  }
}
