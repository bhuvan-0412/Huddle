import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

void main() {
  withServerpod(
    'Fair fares and ride-plate privacy',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person lead;
      late Person sana;
      late Person ravi;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;

      setUp(() async {
        spots = await seeded(base);
        lead = await signUp(base, 'Lead');
        sana = await signUp(base, 'Sana', gender: Gender.female);
        ravi = await signUp(base, 'Ravi');
      });

      Future<PartyDetail> create({
        JoinMode joinMode = JoinMode.instant,
        int quotedFare = 150,
      }) => endpoints.party.create(
        lead.as,
        placeId: spots.placeId,
        dropLat: spots.kothaguda.lat,
        dropLng: spots.kothaguda.lng,
        vehicle: VehicleType.auto,
        joinMode: joinMode,
        womenOnly: false,
        showExactDrop: true,
        leavesInMinutes: 10,
        etaMinutes: 0,
        quotedFare: quotedFare,
      );

      Future<PartyDetail> join(Person who, int id) => endpoints.party.join(
        who.as,
        id,
        etaMinutes: 0,
        destLat: spots.kothaguda.lat,
        destLng: spots.kothaguda.lng,
        radiusM: 1000,
      );

      test('share rises resets check-in and blocks startRide', () async {
        final id = (await create(quotedFare: 150)).party.id;
        await join(sana, id);
        await join(ravi, id);
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(ravi.as, id);
        await endpoints.party.imHere(lead.as, id);

        final session = base.build();
        final sanaRow = await PartyMember.db.findFirstRow(
          session,
          where: (t) =>
              t.partyId.equals(id) & t.profileId.equals(sana.profile.id!),
        );
        expect(sanaRow!.agreedShare, 5000);

        final sanaEvents = endpoints.live.party(sana.as, id);
        final notice = sanaEvents
            .firstWhere(
              (e) => e.type == PartyEventType.fare && e.memberId == sanaRow.id,
            )
            .timeout(const Duration(seconds: 5));

        // 300 / 3 = ₹100 each (higher than ₹50)
        await endpoints.party.updateFare(lead.as, id, 300);
        final ev = await notice;
        expect(ev.message, 'Your share is now ₹100. Check in again.');

        final after = await endpoints.party.get(sana.as, id);
        expect(after.me.status, MemberStatus.joined);
        await expectLater(
          endpoints.party.startRide(lead.as, id),
          failsWith('Check in first'),
        );

        await endpoints.party.imHere(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(ravi.as, id);
        await endpoints.party.startRide(lead.as, id);
      });

      test('someone leaving raises share and resets check-in', () async {
        final id = (await create(quotedFare: 150)).party.id;
        await join(sana, id);
        await join(ravi, id);
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(ravi.as, id);

        // Ravi leaves -> share rises from ₹50 to ₹75 for Sana.
        await endpoints.party.leave(ravi.as, id);
        final after = await endpoints.party.get(sana.as, id);
        expect(after.share, 75);
        expect(after.me.status, MemberStatus.joined);
        await expectLater(
          endpoints.party.startRide(lead.as, id),
          failsWith('Check in first'),
        );
      });

      test('share falls keeps check-in intact', () async {
        final id = (await create(quotedFare: 200)).party.id;
        await join(sana, id);
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(sana.as, id);

        // 160 / 2 = ₹80 each (lower than ₹100)
        await endpoints.party.updateFare(lead.as, id, 160);
        final after = await endpoints.party.get(sana.as, id);
        expect(after.share, 80);
        expect(after.me.status, MemberStatus.here);
      });

      test('updateFare is refused once riding, done, or cancelled', () async {
        final id = (await create(quotedFare: 200)).party.id;
        await join(sana, id);
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.startRide(lead.as, id);

        await expectLater(
          endpoints.party.updateFare(lead.as, id, 220),
          failsWith("can't change the fare"),
        );

        await endpoints.party.finish(lead.as, id);
        await expectLater(
          endpoints.party.updateFare(lead.as, id, 220),
          failsWith("can't change the fare"),
        );

        final id2 = (await create(quotedFare: 150)).party.id;
        await endpoints.party.leave(lead.as, id2);
        await expectLater(
          endpoints.party.updateFare(lead.as, id2, 180),
          failsWith("can't change the fare"),
        );
      });

      test(
        'waiting person never receives the number plate in live event',
        () async {
          final id = (await create(joinMode: JoinMode.approve)).party.id;
          // Waiting applicant on a solo go party.
          await join(sana, id);
          await endpoints.party.go(lead.as, id);

          final sanaStream = endpoints.live.party(sana.as, id);
          final rideEvent = sanaStream
              .firstWhere((e) => e.type == PartyEventType.rideFound)
              .timeout(const Duration(seconds: 5));
          // Let the live stream finish subscribing before the event is sent.
          await Future<void>.delayed(const Duration(milliseconds: 500));
          await endpoints.party.foundRide(lead.as, id, '4321');
          final ev = await rideEvent;
          expect(ev.message, isNull);

          // Waiting person does not get the plate from party.get either.
          expect((await endpoints.party.get(sana.as, id)).ridePlate, isNull);
          // Leader (accepted) does.
          expect((await endpoints.party.get(lead.as, id)).ridePlate, '4321');
        },
      );
    },
  );
}
