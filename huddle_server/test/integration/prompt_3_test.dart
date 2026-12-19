import 'package:huddle_server/src/business/groups.dart';
import 'package:huddle_server/src/business/matching.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

void main() {
  withServerpod(
    'Prompt 3: nearby boards, group codes, and small fixes',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person lead;
      late Person sana;
      late Person ravi;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;

      setUp(() async {
        spots = await seeded(base);
        lead = await signUp(base, 'Lead3');
        sana = await signUp(base, 'Sana3', gender: Gender.female);
        ravi = await signUp(base, 'Ravi3');
      });

      test(
        'party 640 m away shows with distance and party 1.2 km away does not',
        () async {
          final session = base.build();
          // ~111320 m per degree latitude
          const baseLat = 17.4400;
          const baseLng = 78.3800;
          final origin = await Place.db.insertRow(
            session,
            Place(name: 'Origin Stop', lat: baseLat, lng: baseLng),
          );
          final near = await Place.db.insertRow(
            session,
            Place(
              name: 'Near Stop',
              lat: baseLat + 640 / 111320.0,
              lng: baseLng,
            ),
          );
          final far = await Place.db.insertRow(
            session,
            Place(
              name: 'Far Stop',
              lat: baseLat + 1200 / 111320.0,
              lng: baseLng,
            ),
          );
          expect(
            haversineM(origin.lat, origin.lng, near.lat, near.lng),
            closeTo(640, 15),
          );
          expect(
            haversineM(origin.lat, origin.lng, far.lat, far.lng),
            closeTo(1200, 15),
          );

          final nearParty = await endpoints.party.create(
            lead.as,
            placeId: near.id!,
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
          final farParty = await endpoints.party.create(
            ravi.as,
            placeId: far.id!,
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

          final board = await endpoints.party.board(sana.as, origin.id!);
          expect(board.map((p) => p.id), contains(nearParty.party.id));
          expect(board.map((p) => p.id), isNot(contains(farParty.party.id)));
          final row = board.singleWhere((p) => p.id == nearParty.party.id);
          expect(row.pickupDistanceM, inInclusiveRange(600, 680));
        },
      );

      test('live update reaches a nearby pickup within 1 km', () async {
        final session = base.build();
        const baseLat = 17.4500;
        const baseLng = 78.3900;
        final origin = await Place.db.insertRow(
          session,
          Place(name: 'Watch Stop', lat: baseLat, lng: baseLng),
        );
        final near = await Place.db.insertRow(
          session,
          Place(
            name: 'Post Stop',
            lat: baseLat + 640 / 111320.0,
            lng: baseLng,
          ),
        );

        final events = endpoints.live
            .place(sana.as, origin.id!)
            .asBroadcastStream();
        final connected = events
            .firstWhere((e) => e.type == PartyEventType.connected)
            .timeout(const Duration(seconds: 5));
        final created = events
            .firstWhere((e) => e.type == PartyEventType.created)
            .timeout(const Duration(seconds: 5));
        await connected;

        final party = await endpoints.party.create(
          lead.as,
          placeId: near.id!,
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
        final ev = await created;
        expect(ev.partyId, party.party.id);
      });

      test(
        'guessed group number fails until opened with random code',
        () async {
          final group = await endpoints.party.createGroup(
            lead.as,
            name: 'Room 101 Evening',
            lat: spots.kothaguda.lat,
            lng: spots.kothaguda.lng,
          );
          expect(group.code, isNotNull);
          expect(group.code!.length, greaterThanOrEqualTo(8));
          expect(group.closesAt, isNotNull);

          // Sana has not opened with the code -> refused everywhere by ID.
          await expectLater(
            endpoints.party.place(sana.as, group.id!),
            failsWith("doesn't open anything"),
          );
          await expectLater(
            endpoints.party.board(sana.as, group.id!),
            failsWith("doesn't open anything"),
          );
          await expectLater(
            endpoints.live.place(sana.as, group.id!).first,
            failsWith("doesn't open anything"),
          );

          // Opening by code grants access.
          final opened = await endpoints.party.placeByCode(
            sana.as,
            group.code!,
          );
          expect(opened.id, group.id);
          expect(await endpoints.party.place(sana.as, group.id!), isA<Place>());
          expect(await endpoints.party.board(sana.as, group.id!), isEmpty);
        },
      );

      test('closed group refuses new parties and frees its name', () async {
        final session = base.build();
        final group = await endpoints.party.createGroup(
          lead.as,
          name: 'Lab 202',
          lat: spots.kothaguda.lat,
          lng: spots.kothaguda.lng,
        );
        // Duplicate open name is refused.
        await expectLater(
          endpoints.party.createGroup(
            ravi.as,
            name: 'Lab 202',
            lat: spots.kothaguda.lat,
            lng: spots.kothaguda.lng,
          ),
          failsWith('name is taken'),
        );

        // Close the group.
        await Place.db.updateRow(
          session,
          group.copyWith(
            closesAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        );
        await expectLater(
          endpoints.party.create(
            lead.as,
            placeId: group.id!,
            dropLat: spots.kothaguda.lat,
            dropLng: spots.kothaguda.lng,
            vehicle: VehicleType.cab,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 200,
          ),
          failsWith('This group has ended'),
        );

        // Closed group frees its name for a new open group.
        final reopened = await endpoints.party.createGroup(
          ravi.as,
          name: 'Lab 202',
          lat: spots.kothaguda.lat,
          lng: spots.kothaguda.lng,
        );
        expect(reopened.id, isNot(group.id));
        expect(reopened.code, isNot(group.code));
      });

      test(
        'backfillGroups gives old groups a unique code and closesAt',
        () async {
          final session = base.build();
          final oldGroup = await Place.db.insertRow(
            session,
            Place(
              name: 'Legacy Group',
              lat: spots.kothaguda.lat,
              lng: spots.kothaguda.lng,
              group: true,
            ),
          );
          expect(oldGroup.code, isNull);
          expect(oldGroup.closesAt, isNull);

          await backfillGroups(session);
          final updated = await Place.db.findById(session, oldGroup.id!);
          expect(updated!.code, isNotNull);
          expect(updated.code!.length, greaterThanOrEqualTo(8));
          expect(updated.closesAt, isNotNull);
        },
      );

      test('everyone else leaves during Meet reopens the party', () async {
        final p = await endpoints.party.create(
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
          quotedFare: 150,
        );
        await endpoints.party.join(
          sana.as,
          p.party.id,
          etaMinutes: 0,
          destLat: spots.kothaguda.lat,
          destLng: spots.kothaguda.lng,
          radiusM: 1000,
        );
        await endpoints.party.go(lead.as, p.party.id);
        final before = await endpoints.party.get(lead.as, p.party.id);
        expect(before.party.openAtMeet, isFalse);

        await endpoints.party.leave(sana.as, p.party.id);
        final after = await endpoints.party.get(lead.as, p.party.id);
        expect(after.party.openAtMeet, isTrue);
      });

      test('past rides lists only rides with two or more people', () async {
        final solo = await endpoints.party.create(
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
          quotedFare: 150,
        );
        await endpoints.party.go(lead.as, solo.party.id);
        await endpoints.party.imHere(lead.as, solo.party.id);
        await endpoints.party.startRide(lead.as, solo.party.id);
        await endpoints.party.finish(lead.as, solo.party.id);

        expect(await endpoints.ride.past(lead.as), isEmpty);
      });
    },
  );
}
