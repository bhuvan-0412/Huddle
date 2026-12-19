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

      test('follow the person riding, not the person booking', () async {
        final id = (await create(sana)).party.id;
        expect(await board(ravi), isNot(contains(id)));
        expect(await board(ravi, riding: Gender.female), contains(id));
        expect(await board(sana), contains(id));
        expect(await board(sana, riding: Gender.male), isNot(contains(id)));

        await expectLater(join(ravi, id), failsWith('no longer available'));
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
          create(
            sana,
            rider: Rider(name: 'Anil', gender: Gender.male),
          ),
          failsWith('women riders'),
        );
      });

      test('a seat booked for someone else always asks the leader', () async {
        final id = (await create(sana)).party.id;
        final asked = await join(ravi, id, rider: amma);
        expect(asked.me.status, MemberStatus.requested);

        final request = (await endpoints.party.get(
          sana.as,
          id,
        )).requests.single;
        expect(request.shownName, 'Amma');
        expect(request.bookedBy, 'Ravi');
        final seated = await endpoints.party.approve(sana.as, request.id);
        expect(seated.members.map((m) => m.shownName), ['Sana', 'Amma']);

        await endpoints.chat.send(ravi.as, id, 'She has a blue bag');
        final lines = await endpoints.chat.list(sana.as, id);
        expect(lines.last.senderName, 'Ravi, for Amma');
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

      test('two different reports pause women-only access', () async {
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        final zoya = await signUp(base, 'Zoya', gender: Gender.female);
        final id = (await create(sana)).party.id;
        await join(meena, id);
        final zoyaId = (await join(zoya, id)).me.id;

        for (final times in [1, 2]) {
          await endpoints.safety.report(
            sana.as,
            zoyaId,
            ReportReason.notAWoman,
            '$times',
          );
        }
        // The same person twice counts once.
        expect(
          (await endpoints.profile.get(zoya.as)).womenOnlyPaused,
          isFalse,
        );
        await endpoints.safety.report(
          meena.as,
          zoyaId,
          ReportReason.notAWoman,
          '',
        );
        expect((await endpoints.profile.get(zoya.as)).womenOnlyPaused, isTrue);

        await endpoints.party.leave(zoya.as, id);
        final other = await signUp(base, 'Other', gender: Gender.female);
        final next = (await create(other)).party.id;
        expect(await board(zoya), isNot(contains(next)));
        // Booking for a woman doesn't get around it.
        expect(
          await board(zoya, riding: Gender.female),
          isNot(contains(next)),
        );
        await expectLater(join(zoya, next), failsWith('no longer available'));
        await expectLater(create(zoya), failsWith('paused'));
        expect(await create(zoya, womenOnly: false), isA<PartyDetail>());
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
