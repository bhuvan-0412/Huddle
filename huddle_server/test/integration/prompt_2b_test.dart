import 'package:huddle_server/src/business/practice.dart';
import 'package:huddle_server/src/endpoints/party_endpoint.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

void main() {
  withServerpod(
    'Prompt 2B fixes',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person lead;
      late Person sana;
      late Person ravi;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;

      setUp(() async {
        spots = await seeded(base);
        lead = await signUp(base, 'Lead2B');
        sana = await signUp(base, 'Sana2B', gender: Gender.female);
        ravi = await signUp(base, 'Ravi2B');
      });

      test(
        'current skips a legacy women-only seat for a non-woman while get and live refuse him',
        () async {
          final session = base.build();
          final womenParty = await endpoints.party.create(
            sana.as,
            placeId: spots.placeId,
            dropLat: spots.kothaguda.lat,
            dropLng: spots.kothaguda.lng,
            vehicle: VehicleType.cab,
            joinMode: JoinMode.instant,
            womenOnly: true,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 200,
          );
          final legacyId = womenParty.party.id;

          // Simulate a man who already had a seat before Prompt 1.
          await PartyMember.db.insertRow(
            session,
            PartyMember(
              partyId: legacyId,
              profileId: ravi.profile.id!,
              status: MemberStatus.joined,
              etaAt: DateTime.now().toUtc(),
              tripToken: 'legacy-token-$legacyId',
            ),
          );

          // current() skips it and returns null (no error).
          expect(await endpoints.party.current(ravi.as), isNull);

          // If he has a valid ordinary party too, current() returns that one.
          final openParty = await endpoints.party.create(
            lead.as,
            placeId: spots.placeId,
            dropLat: spots.garden.lat,
            dropLng: spots.garden.lng,
            vehicle: VehicleType.cab,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 180,
          );
          await PartyMember.db.insertRow(
            session,
            PartyMember(
              partyId: openParty.party.id,
              profileId: ravi.profile.id!,
              status: MemberStatus.joined,
              etaAt: DateTime.now().toUtc(),
              joinedAt: DateTime.now().toUtc().subtract(
                const Duration(minutes: 5),
              ),
              tripToken: 'open-token-${openParty.party.id}',
            ),
          );
          final current = await endpoints.party.current(ravi.as);
          expect(current?.party.id, openParty.party.id);

          // get() and live.party() still refuse the women-only party.
          await expectLater(
            endpoints.party.get(ravi.as, legacyId),
            failsWith('no longer available'),
          );
          await expectLater(
            endpoints.live.party(ravi.as, legacyId).first,
            failsWith('no longer available'),
          );
        },
      );

      test(
        'practice rider check-in saves agreedShare and leaveBehind resets the other',
        () async {
          final created = await endpoints.party.create(
            lead.as,
            placeId: spots.placeId,
            dropLat: spots.kothaguda.lat,
            dropLng: spots.kothaguda.lng,
            vehicle: VehicleType.auto,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 180,
            practice: true,
          );
          final id = created.party.id;
          final session = base.build();
          await advancePractice(session, id, PracticeStep.joinAsha);
          await advancePractice(session, id, PracticeStep.joinRavi);
          await endpoints.party.go(lead.as, id);
          await advancePractice(session, id, PracticeStep.hereAsha);

          final ashaProfile = await Profile.db.findFirstRow(
            session,
            where: (t) => t.phone.equals(practiceAshaPhone),
          );
          final ashaRow = await PartyMember.db.findFirstRow(
            session,
            where: (t) =>
                t.partyId.equals(id) & t.profileId.equals(ashaProfile!.id!),
          );
          expect(ashaRow!.agreedShare, 6000); // ₹180 / 3 = ₹60

          final raviProfile = await Profile.db.findFirstRow(
            session,
            where: (t) => t.phone.equals(practiceRaviPhone),
          );
          final raviRow = await PartyMember.db.findFirstRow(
            session,
            where: (t) =>
                t.partyId.equals(id) & t.profileId.equals(raviProfile!.id!),
          );

          // Leave Practice Ravi behind -> share rises from ₹60 to ₹90.
          await endpoints.party.leaveBehind(lead.as, raviRow!.id!);
          final resetAsha = await PartyMember.db.findById(session, ashaRow.id!);
          expect(resetAsha!.status, MemberStatus.joined);
          expect(resetAsha.agreedShare, isNull);

          // Re-running practice check-in checks Asha back in at the new share.
          await advancePractice(session, id, PracticeStep.hereAsha);
          final rechecked = await PartyMember.db.findById(session, ashaRow.id!);
          expect(rechecked!.status, MemberStatus.here);
          expect(rechecked.agreedShare, 9000); // ₹180 / 2 = ₹90
        },
      );

      test(
        'flashlight pattern is chosen by colorIndex alone so nearby parties differ',
        () async {
          final p1 = await endpoints.party.create(
            lead.as,
            placeId: spots.placeId,
            dropLat: spots.kothaguda.lat,
            dropLng: spots.kothaguda.lng,
            vehicle: VehicleType.cab,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 200,
          );
          final p2 = await endpoints.party.create(
            ravi.as,
            placeId: spots.placeId,
            dropLat: spots.garden.lat,
            dropLng: spots.garden.lng,
            vehicle: VehicleType.cab,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 200,
          );
          await endpoints.party.go(lead.as, p1.party.id);
          await endpoints.party.go(ravi.as, p2.party.id);
          final d1 = await endpoints.party.get(lead.as, p1.party.id);
          final d2 = await endpoints.party.get(ravi.as, p2.party.id);

          expect(d1.colorIndex, isNot(d2.colorIndex));
          expect(
            d1.flashPattern,
            goFlashPatterns[d1.colorIndex! % goFlashPatterns.length],
          );
          expect(
            d2.flashPattern,
            goFlashPatterns[d2.colorIndex! % goFlashPatterns.length],
          );
          expect(d1.flashPattern, isNot(d2.flashPattern));
        },
      );

      test(
        'practice rides never broadcast a Go banner on the public board',
        () async {
          final created = await endpoints.party.create(
            lead.as,
            placeId: spots.placeId,
            dropLat: spots.kothaguda.lat,
            dropLng: spots.kothaguda.lng,
            vehicle: VehicleType.auto,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 180,
            practice: true,
          );
          final boardEvents = endpoints.live
              .place(ravi.as, spots.placeId)
              .asBroadcastStream();
          final connected = boardEvents
              .firstWhere((e) => e.type == PartyEventType.connected)
              .timeout(const Duration(seconds: 5));
          await connected;

          final seenGo = <PartyEvent>[];
          final sub = boardEvents.listen((e) {
            if (e.type == PartyEventType.go) seenGo.add(e);
          });
          addTearDown(sub.cancel);

          await endpoints.party.go(lead.as, created.party.id);
          await Future<void>.delayed(const Duration(milliseconds: 250));
          expect(seenGo, isEmpty);
        },
      );
    },
  );
}
