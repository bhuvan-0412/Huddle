import 'package:huddle_server/src/business/seed.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

final amma = Rider(name: ' Amma ', gender: Gender.female);

void main() {
  withServerpod(
    'Women-only parties and seats for someone else',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person ravi;
      late Person sana;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;

      setUp(() async {
        spots = await seeded(base);
        ravi = await signUp(base, 'Ravi');
        sana = await signUp(base, 'Sana', gender: Gender.female);
      });

      Future<PartyDetail> create(
        Person who, {
        bool womenOnly = true,
        Rider? rider,
        bool? practice,
      }) => endpoints.party.create(
        who.as,
        placeId: spots.placeId,
        dropLat: spots.kothaguda.lat,
        dropLng: spots.kothaguda.lng,
        vehicle: VehicleType.cab,
        joinMode: JoinMode.instant,
        womenOnly: womenOnly,
        showExactDrop: true,
        leavesInMinutes: 10,
        etaMinutes: 0,
        quotedFare: 200,
        rider: rider,
        practice: practice,
      );

      Future<PartyDetail> join(Person who, int id, {Rider? rider}) =>
          endpoints.party.join(
            who.as,
            id,
            etaMinutes: 0,
            destLat: spots.kothaguda.lat,
            destLng: spots.kothaguda.lng,
            radiusM: 1000,
            rider: rider,
          );

      Future<Iterable<int>> board(Person who, {Gender? riding}) async =>
          (await endpoints.party.board(
            who.as,
            spots.placeId,
            riding: riding,
          )).map((p) => p.id);

      test(
        'man booking for a woman cannot see, search, create, join, or watch',
        () async {
          final id = (await create(sana)).party.id;
          expect(await board(ravi), isNot(contains(id)));
          expect(await board(ravi, riding: Gender.female), isNot(contains(id)));
          expect(await board(sana), contains(id));
          expect(await board(sana, riding: Gender.male), isNot(contains(id)));

          final found = await endpoints.party.search(
            ravi.as,
            placeId: spots.placeId,
            destLat: spots.kothaguda.lat,
            destLng: spots.kothaguda.lng,
            radiusM: 1000,
            etaMinutes: 0,
            riding: Gender.female,
          );
          expect(found.map((p) => p.id), isNot(contains(id)));

          await expectLater(
            endpoints.party.get(ravi.as, id),
            failsWith("not in this party"),
          );
          await expectLater(
            endpoints.live.party(ravi.as, id).first,
            failsWith('no longer available'),
          );

          await expectLater(join(ravi, id), failsWith('no longer available'));
          await expectLater(
            join(ravi, id, rider: amma),
            failsWith('no longer available'),
          );
          await expectLater(
            join(
              ravi,
              id,
              rider: Rider(name: 'Anil', gender: Gender.male),
            ),
            failsWith('no longer available'),
          );
          await expectLater(create(ravi), failsWith('women riders'));
          await expectLater(
            create(ravi, rider: amma),
            failsWith('women riders'),
          );
          await expectLater(
            create(sana, rider: amma),
            failsWith('riding herself'),
          );
          await expectLater(
            create(
              sana,
              rider: Rider(name: 'Anil', gender: Gender.male),
            ),
            failsWith('women riders'),
          );
        },
      );

      test('woman booking for another woman always asks the leader', () async {
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        final id = (await create(sana)).party.id;
        final asked = await join(meena, id, rider: amma);
        expect(asked.me.status, MemberStatus.requested);

        final request = (await endpoints.party.get(
          sana.as,
          id,
        )).requests.single;
        expect(request.shownName, 'Amma');
        expect(request.bookedBy, 'Meena');
        final seated = await endpoints.party.approve(sana.as, request.id);
        expect(seated.members.map((m) => m.shownName), ['Sana', 'Amma']);

        await endpoints.chat.send(meena.as, id, 'She has a blue bag');
        final lines = await endpoints.chat.list(sana.as, id);
        expect(lines.last.senderName, 'Meena, for Amma');
      });

      test(
        'handover skips booked seats and cancels when no eligible woman remains',
        () async {
          final meena = await signUp(base, 'Meena', gender: Gender.female);
          final zoya = await signUp(base, 'Zoya', gender: Gender.female);
          final id = (await create(sana)).party.id;

          // Meena joins first, but for someone else (Amma).
          final asked = await join(meena, id, rider: amma);
          await endpoints.party.approve(sana.as, asked.me.id);
          // Zoya joins second, riding herself.
          await join(zoya, id);

          // Sana leaves -> leadership skips Meena (booked seat) and goes to Zoya.
          await endpoints.party.leave(sana.as, id);
          final after = await endpoints.party.get(zoya.as, id);
          expect(after.me.isLeader, isTrue);

          // Zoya leaves -> only Meena (booked seat) remains, so party cancels.
          final events = endpoints.live.party(meena.as, id).asBroadcastStream();
          final connected = events
              .firstWhere((e) => e.type == PartyEventType.connected)
              .timeout(const Duration(seconds: 5));
          final cancelled = events
              .firstWhere((e) => e.type == PartyEventType.cancelled)
              .timeout(const Duration(seconds: 5));
          await connected;
          await endpoints.party.leave(zoya.as, id);
          final ev = await cancelled;
          expect(ev.message, contains('No eligible leader'));
          final session = base.build();
          final partyRow = await Party.db.findById(session, id);
          expect(partyRow!.status, PartyStatus.cancelled);
        },
      );

      test('a blocked or paused person cannot be approved', () async {
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        final zoya = await signUp(base, 'Zoya', gender: Gender.female);
        final id = (await create(sana)).party.id;
        final asked = await join(meena, id, rider: amma);
        await join(zoya, id);

        // Sana blocks Meena after the request was created.
        final session = base.build();
        await Block.db.insertRow(
          session,
          Block(blockerId: sana.profile.id!, blockedId: meena.profile.id!),
        );
        await expectLater(
          endpoints.party.approve(sana.as, asked.me.id),
          failsWith('block'),
        );

        // Remove block, then pause Meena's women-only access.
        await Block.db.deleteWhere(
          session,
          where: (t) =>
              t.blockerId.equals(sana.profile.id!) &
              t.blockedId.equals(meena.profile.id!),
        );
        await Profile.db.updateWhere(
          session,
          where: (t) => t.id.equals(meena.profile.id!),
          columnValues: (t) => [t.womenOnlyPausedAt(DateTime.now().toUtc())],
        );
        await expectLater(
          endpoints.party.approve(sana.as, asked.me.id),
          failsWith('no longer join women-only'),
        );
      });

      test('an ordinary party seats a booked rider at once', () async {
        final id = (await create(sana, womenOnly: false)).party.id;
        final detail = await join(ravi, id, rider: amma);
        expect(detail.me.status, MemberStatus.joined);
        expect(detail.me.shownName, 'Amma');
        await expectLater(
          create(
            sana,
            rider: Rider(name: '  ', gender: Gender.female),
          ),
          failsWith("rider's name"),
        );
      });

      test(
        'two different reports in a riding or finished party pause access',
        () async {
          final meena = await signUp(base, 'Meena', gender: Gender.female);
          final zoya = await signUp(base, 'Zoya', gender: Gender.female);
          final id = (await create(sana)).party.id;
          await join(meena, id);
          final zoyaId = (await join(zoya, id)).me.id;

          // Reports before riding do not pause women-only access.
          await endpoints.safety.report(
            sana.as,
            zoyaId,
            ReportReason.notAWoman,
            'early 1',
          );
          await endpoints.safety.report(
            meena.as,
            zoyaId,
            ReportReason.notAWoman,
            'early 2',
          );
          expect(
            (await endpoints.profile.get(zoya.as)).womenOnlyPaused,
            isFalse,
          );

          // Start a fresh party and ride it.
          await endpoints.party.leave(sana.as, id);
          await endpoints.party.leave(meena.as, id);
          await endpoints.party.leave(zoya.as, id);
          final id2 = (await create(sana)).party.id;
          final meena2 = await signUp(base, 'Meena2', gender: Gender.female);
          final zoya2 = await signUp(base, 'Zoya2', gender: Gender.female);
          await join(meena2, id2);
          final zoya2Id = (await join(zoya2, id2)).me.id;
          await endpoints.party.go(sana.as, id2);
          await endpoints.party.imHere(sana.as, id2);
          await endpoints.party.imHere(meena2.as, id2);
          await endpoints.party.imHere(zoya2.as, id2);
          await endpoints.party.startRide(sana.as, id2);

          for (final times in [1, 2]) {
            await endpoints.safety.report(
              sana.as,
              zoya2Id,
              ReportReason.notAWoman,
              '$times',
            );
          }
          // The same person twice counts once.
          expect(
            (await endpoints.profile.get(zoya2.as)).womenOnlyPaused,
            isFalse,
          );
          await endpoints.safety.report(
            meena2.as,
            zoya2Id,
            ReportReason.notAWoman,
            '',
          );
          expect(
            (await endpoints.profile.get(zoya2.as)).womenOnlyPaused,
            isTrue,
          );

          await endpoints.party.finish(sana.as, id2);
          final other = await signUp(base, 'Other', gender: Gender.female);
          final next = (await create(other)).party.id;
          expect(await board(zoya2), isNot(contains(next)));
          // Booking for a woman doesn't get around it.
          expect(
            await board(zoya2, riding: Gender.female),
            isNot(contains(next)),
          );
          await expectLater(
            join(zoya2, next),
            failsWith('no longer available'),
          );
          await expectLater(create(zoya2), failsWith('paused'));
          expect(await create(zoya2, womenOnly: false), isA<PartyDetail>());
        },
      );

      test('reporting a booked seat does not pause the booker', () async {
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        final booker = await signUp(base, 'Booker', gender: Gender.female);
        final id = (await create(sana)).party.id;
        await join(meena, id);
        final asked = await join(booker, id, rider: amma);
        await endpoints.party.approve(sana.as, asked.me.id);
        await endpoints.party.go(sana.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(meena.as, id);
        await endpoints.party.imHere(booker.as, id);
        await endpoints.party.startRide(sana.as, id);

        await endpoints.safety.report(
          sana.as,
          asked.me.id,
          ReportReason.notAWoman,
          'r1',
        );
        await endpoints.safety.report(
          meena.as,
          asked.me.id,
          ReportReason.notAWoman,
          'r2',
        );
        expect(
          (await endpoints.profile.get(booker.as)).womenOnlyPaused,
          isFalse,
        );
        final session = base.build();
        final stored = await Report.db.find(
          session,
          where: (t) => t.reportedId.equals(booker.profile.id!),
        );
        expect(stored, hasLength(2));
      });

      test('"not a woman" is refused outside women-only parties', () async {
        final id = (await create(sana, womenOnly: false)).party.id;
        final raviId = (await join(ravi, id)).me.id;
        await expectLater(
          endpoints.safety.report(
            sana.as,
            raviId,
            ReportReason.notAWoman,
            '',
          ),
          failsWith('women-only'),
        );
      });

      test('practice rides cannot be women only', () async {
        await expectLater(
          create(sana, practice: true),
          failsWith('Practice'),
        );
      });

      test('past rides list finished shared rides, never practice', () async {
        final id = (await create(sana, womenOnly: false)).party.id;
        await join(ravi, id, rider: amma);
        expect(await endpoints.ride.past(ravi.as), isEmpty);
        await endpoints.party.go(sana.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(ravi.as, id);
        await endpoints.party.startRide(sana.as, id);
        await endpoints.party.finish(sana.as, id);
        final ride = (await endpoints.ride.past(ravi.as)).single;
        expect(ride.people, 2);
        expect(ride.share, 100);
        expect(ride.riderName, 'Amma');
        expect((await endpoints.ride.past(sana.as)).single.riderName, isNull);
      });

      test('the old starting pickups are cleared away', () async {
        final session = base.build();
        final made = await Place.db.insert(session, [
          Place(name: 'Ameerpet Metro Exit A', lat: 17.4357, lng: 78.4446),
          Place(name: 'Ameerpet Metro Exit B', lat: 17.4353, lng: 78.4451),
        ]);
        spots = (
          placeId: made.first.id!,
          kothaguda: spots.kothaguda,
          garden: spots.garden,
          begumpet: spots.begumpet,
        );
        await create(sana, womenOnly: false);
        await seedPlaces(session);
        // One with a ride is renamed, the unused one is gone.
        final kept = await Place.db.findById(session, made.first.id!);
        expect(kept!.name, startsWith('Near Ameerpet'));
        expect(await Place.db.findById(session, made.last.id!), isNull);
        // Leaving from right there makes a fresh pickup, not the old one.
        final now = await endpoints.party.pickupAt(ravi.as, 17.4357, 78.4446);
        expect(now.id, isNot(kept.id));
        expect(now.name, isNot(contains('old')));
      });
    },
  );
}
