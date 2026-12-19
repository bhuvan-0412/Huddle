import 'package:huddle_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show Uuid;
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

void main() {
  withServerpod(
    'Given a pickup point',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person leader;
      late Person sana;
      late Person ravi;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;

      setUp(() async {
        spots = await seeded(base);
        leader = await signUp(base, 'Arjun');
        sana = await signUp(
          base,
          'Sana',
          gender: Gender.female,
          language: AppLanguage.hi,
        );
        ravi = await signUp(base, 'Ravi', language: AppLanguage.te);
      });

      Future<PartyDetail> post(
        Person who, {
        JoinMode joinMode = JoinMode.instant,
        bool womenOnly = false,
        bool showExactDrop = false,
        int fare = 180,
        int leaves = 10,
        int eta = 5,
      }) => endpoints.party.create(
        who.as,
        placeId: spots.placeId,
        dropLat: spots.kothaguda.lat,
        dropLng: spots.kothaguda.lng,
        vehicle: VehicleType.auto,
        joinMode: joinMode,
        womenOnly: womenOnly,
        showExactDrop: showExactDrop,
        quotedFare: fare,
        leavesInMinutes: leaves,
        etaMinutes: eta,
      );

      Future<PartyDetail> join(
        Person who,
        int id, {
        Area? dest,
        int radius = 500,
        int eta = 5,
      }) => endpoints.party.join(
        who.as,
        id,
        etaMinutes: eta,
        destLat: (dest ?? spots.garden).lat,
        destLng: (dest ?? spots.garden).lng,
        radiusM: radius,
      );

      Future<Set<int>> search(
        Person who,
        Area dest, {
        int radius = 1000,
        int eta = 5,
      }) async => {
        for (final p in await endpoints.party.search(
          who.as,
          placeId: spots.placeId,
          destLat: dest.lat,
          destLng: dest.lng,
          radiusM: radius,
          etaMinutes: eta,
        ))
          p.id,
      };

      test('search respects distance and arrival time', () async {
        final id = (await post(leader)).party.id;
        expect(await search(sana, spots.garden), contains(id));
        expect(
          await search(sana, spots.garden, radius: 200),
          isNot(contains(id)),
        );
        expect(await search(sana, spots.begumpet), isNot(contains(id)));
        expect(await search(sana, spots.garden, eta: 15), isNot(contains(id)));
      });

      test('only one of two people gets the last seat', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        final others = [
          ravi,
          for (var i = 0; i < 4; i++) await signUp(base, 'P$i'),
        ];
        final results = await Future.wait([
          for (final p in others)
            join(
              p,
              id,
            ).then((_) => true).onError<HuddleException>((_, _) => false),
        ]);
        expect(results.where((ok) => ok), hasLength(1));
        final detail = await endpoints.party.get(leader.as, id);
        expect(detail.party.seatsTaken, 3);
        expect(detail.party.status, PartyStatus.full);
      });

      test('one person cannot join two parties at once', () async {
        final a = (await post(leader)).party.id;
        final b = (await post(ravi)).party.id;
        final results = await Future.wait([
          for (final id in [a, b])
            join(
              sana,
              id,
            ).then((_) => true).onError<HuddleException>((_, _) => false),
        ]);
        expect(results.where((ok) => ok), hasLength(1));
      });

      test('women-only parties are hidden from and closed to others', () async {
        await expectLater(
          post(leader, womenOnly: true),
          failsWith('Only women'),
        );
        final id = (await post(sana, womenOnly: true)).party.id;
        final board = await endpoints.party.board(ravi.as, spots.placeId);
        expect(board.map((p) => p.id), isNot(contains(id)));
        expect(await search(ravi, spots.garden), isNot(contains(id)));
        await expectLater(
          join(ravi, id),
          failsWith('no longer available'),
        );
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        expect(await search(meena, spots.garden), contains(id));
      });

      test('men get no live event about a women-only party', () async {
        final hisEvents = <PartyEvent>[];
        final herEvents = <PartyEvent>[];
        final his = endpoints.live
            .place(ravi.as, spots.placeId)
            .listen(hisEvents.add);
        final meena = await signUp(base, 'Meena', gender: Gender.female);
        final hers = endpoints.live
            .place(meena.as, spots.placeId)
            .listen(herEvents.add);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        final id = (await post(sana, womenOnly: true)).party.id;
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(herEvents.map((e) => e.partyId), contains(id));
        expect(hisEvents.map((e) => e.partyId), isNot(contains(id)));
        await his.cancel();
        await hers.cancel();
      });

      test('nothing private reaches another member', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        final seen = (await endpoints.party.get(sana.as, id)).toString();
        expect(seen, contains('Arjun'));
        expect(seen, isNot(contains(leader.profile.phone)));
        expect(seen, isNot(contains('+919111111111')));
        expect(seen, isNot(contains('gender')));
      });

      test('outsiders and unapproved people cannot read the party', () async {
        final id = (await post(leader, joinMode: JoinMode.approve)).party.id;
        await expectLater(
          endpoints.party.get(ravi.as, id),
          failsWith('not in this party'),
        );
        await join(sana, id);
        await expectLater(
          endpoints.chat.list(sana.as, id),
          failsWith('not in this party'),
        );
        await expectLater(
          endpoints.live.party(ravi.as, id).first,
          failsWith('not in this party'),
        );
      });

      test('the leader approves or declines requests', () async {
        final id = (await post(leader, joinMode: JoinMode.approve)).party.id;
        final pending = await join(sana, id);
        expect(pending.me.status, MemberStatus.requested);
        expect(pending.party.seatsTaken, 1);
        await join(ravi, id);

        await expectLater(
          endpoints.party.approve(sana.as, pending.me.id),
          failsWith('Only the leader'),
        );
        final requests = (await endpoints.party.get(leader.as, id)).requests;
        expect(requests.map((r) => r.shownName), ['Sana', 'Ravi']);
        await endpoints.party.approve(leader.as, requests[0].id);
        final after = await endpoints.party.decline(leader.as, requests[1].id);
        expect(after.party.seatsTaken, 2);
        expect(after.requests, isEmpty);
        await expectLater(
          join(ravi, id),
          failsWith('declined'),
        );
      });

      test('a leaving leader hands over, and the last one cancels', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        await join(ravi, id);
        await endpoints.party.leave(leader.as, id);
        final now = await endpoints.party.get(ravi.as, id);
        expect(now.party.leaderName, 'Sana');
        expect(now.party.status, PartyStatus.open);
        await endpoints.party.leave(sana.as, id);
        await endpoints.party.leave(ravi.as, id);
        expect(await endpoints.party.current(ravi.as), isNull);
        final board = await endpoints.party.board(ravi.as, spots.placeId);
        expect(board.map((p) => p.id), isNot(contains(id)));
      });

      test('waiting moves the leaving time for everyone', () async {
        final before = await post(leader);
        final id = before.party.id;
        await join(sana, id);
        await expectLater(
          endpoints.party.wait(sana.as, id, 3),
          failsWith('Only the leader'),
        );
        await endpoints.party.wait(leader.as, id, 3);
        final after = await endpoints.party.get(sana.as, id);
        expect(
          after.party.leavesAt.difference(before.party.leavesAt),
          const Duration(minutes: 3),
        );
      });

      test('a quick reply is read in each language', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        await join(ravi, id);
        await endpoints.chat.send(sana.as, id, 'क्या आप 3 मिनट रुक सकते हैं?');
        Future<ChatLine> last(Person p) async =>
            (await endpoints.chat.list(p.as, id)).last;
        expect((await last(leader)).text, 'Can you wait 3 min?');
        expect((await last(ravi)).text, '3 నిమిషాలు ఆగగలరా?');
        expect((await last(sana)).isMine, isTrue);
        expect((await last(sana)).original, isNull);
      });

      test('running late moves your arrival time', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        DateTime due(PartyDetail d) => d.me.etaAt;
        final before = due(await endpoints.party.get(sana.as, id));
        await endpoints.chat.send(sana.as, id, 'Running 2 min late');
        final after = due(await endpoints.party.get(sana.as, id));
        expect(after.difference(before).inSeconds, closeTo(120, 3));
      });

      test('a hidden drop shows only the area until you are in', () async {
        final id = (await post(leader)).party.id;
        final onBoard = (await endpoints.party.board(
          sana.as,
          spots.placeId,
        )).firstWhere((p) => p.id == id);
        expect(onBoard.dropLabel, 'Kondapur area');
        expect(onBoard.quotedFare, 180);
        expect(onBoard.toString(), isNot(contains('Kothaguda')));
        final found = (await endpoints.party.search(
          sana.as,
          placeId: spots.placeId,
          destLat: spots.garden.lat,
          destLng: spots.garden.lng,
          radiusM: 500,
          etaMinutes: 5,
        )).firstWhere((p) => p.id == id);
        expect(found.toString(), isNot(contains('Kothaguda')));
        expect(found.toString(), isNot(contains('${spots.kothaguda.lat}')));
        expect(found.dropLat, isNull);
        expect(found.dropDistanceM! % 100, 0);
        final inside = (await join(sana, id)).party;
        expect(inside.dropLabel, 'Kothaguda Junction');
        expect(inside.dropLat, spots.kothaguda.lat);
      });

      test('a request does not reveal a hidden drop', () async {
        final id = (await post(leader, joinMode: JoinMode.approve)).party.id;
        final asked = await join(sana, id);
        expect(asked.party.dropLat, isNull);
        expect(asked.party.dropLabel, 'Kondapur area');
      });

      test('a pin is named after the nearest landmark', () async {
        final pinned = await endpoints.party.create(
          leader.as,
          placeId: spots.placeId,
          dropLat: spots.garden.lat + 0.002,
          dropLng: spots.garden.lng - 0.002,
          vehicle: VehicleType.cab,
          joinMode: JoinMode.instant,
          womenOnly: false,
          showExactDrop: true,
          leavesInMinutes: 10,
          etaMinutes: 0,
          quotedFare: 200,
        );
        expect(pinned.party.dropLabel, endsWith(' area'));
      });

      test('a new fare reaches everyone, who must agree again', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        await endpoints.party.go(leader.as, id);
        await endpoints.party.imHere(sana.as, id);
        await expectLater(
          endpoints.party.updateFare(sana.as, id, 10),
          failsWith('Only the leader'),
        );
        await endpoints.party.updateFare(leader.as, id, 240);
        final now = await endpoints.party.get(sana.as, id);
        expect(now.share, 120);
        expect(now.me.status, MemberStatus.joined);
      });

      test('nobody can join a party outside the distance they chose', () async {
        final id = (await post(leader)).party.id;
        await expectLater(
          join(sana, id, dest: spots.begumpet, radius: 1000),
          failsWith('further from your destination'),
        );
      });

      test('blocking hides both people from each other', () async {
        final id = (await post(leader)).party.id;
        final arjun = (await join(sana, id)).members.first.id;
        await endpoints.chat.send(leader.as, id, 'hello there');
        await endpoints.safety.report(
          sana.as,
          arjun,
          ReportReason.harassment,
          '',
        );
        final lines = await endpoints.chat.list(sana.as, id);
        expect(lines.map((l) => l.text), isNot(contains('hello there')));
        await endpoints.party.leave(sana.as, id);

        expect(await search(sana, spots.garden), isNot(contains(id)));
        await expectLater(join(sana, id), failsWith('no longer available'));
        final hers = (await post(sana)).party.id;
        expect(await search(leader, spots.garden), isNot(contains(hers)));

        final blocks = await endpoints.safety.blocked(sana.as);
        expect(blocks.single.shownName, 'Arjun');
        await endpoints.safety.unblock(sana.as, blocks.single.id);
        expect(await search(leader, spots.garden), contains(hers));
      });

      test('only people who met can be reported', () async {
        final id = (await post(leader)).party.id;
        final arjun = (await endpoints.party.get(leader.as, id)).me.id;
        await expectLater(
          endpoints.safety.report(ravi.as, arjun, ReportReason.other, ''),
          failsWith('not in this party'),
        );
      });

      test('a no-show counts only after the leaving time', () async {
        Future<int> missed({required bool late}) async {
          final guest = await signUp(base, 'Guest');
          final party = (await post(leader)).party;
          await join(sana, party.id);
          final guestId = (await join(guest, party.id)).me.id;
          await endpoints.party.go(leader.as, party.id);
          if (late) {
            final past = DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            );
            final session = base.build();
            await Party.db.updateWhere(
              session,
              where: (t) => t.id.equals(party.id),
              columnValues: (t) => [t.leavesAt(past)],
            );
            await PartyMember.db.updateWhere(
              session,
              where: (t) => t.id.equals(guestId),
              columnValues: (t) => [t.etaAt(past)],
            );
          }
          await endpoints.party.leaveBehind(leader.as, guestId);
          await endpoints.party.leave(sana.as, party.id);
          await endpoints.party.leave(leader.as, party.id);
          return (await post(guest)).me.noShows;
        }

        expect(await missed(late: false), 0);
        expect(await missed(late: true), 1);
      });

      test('the leader can mark someone unpaid and take it back', () async {
        final id = (await post(leader)).party.id;
        final sanaId = (await join(sana, id)).me.id;
        await endpoints.party.go(leader.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.startRide(leader.as, id);
        await endpoints.party.finish(leader.as, id);
        await expectLater(
          endpoints.party.markUnpaid(sana.as, sanaId, true),
          failsWith('paid the driver'),
        );
        await endpoints.party.markUnpaid(leader.as, sanaId, true);
        expect((await endpoints.party.get(sana.as, id)).me.unpaidRides, 1);
        await endpoints.party.markUnpaid(leader.as, sanaId, false);
        expect((await endpoints.party.get(sana.as, id)).me.unpaidRides, 0);
      });

      test('whoever finds the ride is paid back, not the leader', () async {
        final id = (await post(leader)).party.id;
        final sanaId = (await join(sana, id)).me.id;
        final raviId = (await join(ravi, id)).me.id;
        await expectLater(
          endpoints.party.foundRide(sana.as, id, '4821'),
          failsWith('once the leader taps Go'),
        );
        await endpoints.party.go(leader.as, id);
        await expectLater(
          endpoints.party.foundRide(sana.as, id, 'TS09'),
          failsWith('last 4 digits'),
        );
        await endpoints.party.foundRide(sana.as, id, '821');
        final seen = await endpoints.party.get(ravi.as, id);
        expect(seen.ridePlate, '0821');
        expect(seen.members.singleWhere((m) => m.isPayer).id, sanaId);
        await expectLater(
          endpoints.party.foundRide(ravi.as, id, '1111'),
          failsWith('already found'),
        );

        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.imHere(ravi.as, id);
        await endpoints.party.startRide(leader.as, id);
        await endpoints.party.finish(leader.as, id);
        await expectLater(
          endpoints.party.markUnpaid(leader.as, raviId, true),
          failsWith('paid the driver'),
        );
        final after = await endpoints.party.markUnpaid(sana.as, raviId, true);
        expect(
          after.members.singleWhere((m) => m.id == raviId).unpaidHere,
          isTrue,
        );
      });

      test('a ride goes with the person who found it', () async {
        final id = (await post(leader)).party.id;
        await join(sana, id);
        await join(ravi, id);
        await endpoints.party.go(leader.as, id);
        await endpoints.party.foundRide(sana.as, id, '4821');
        await endpoints.party.leave(sana.as, id);
        final left = await endpoints.party.get(ravi.as, id);
        expect(left.ridePlate, isNull);
        expect(left.members.singleWhere((m) => m.isPayer).isLeader, isTrue);
      });

      test('the board counts the people looking at it', () async {
        final seen = <String?>[];
        final a = endpoints.live.place(sana.as, spots.placeId).listen((e) {
          if (e.type == PartyEventType.presence) seen.add(e.message);
        });
        await Future<void>.delayed(const Duration(milliseconds: 200));
        final b = endpoints.live.place(ravi.as, spots.placeId).listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await b.cancel();
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await a.cancel();
        expect(seen, ['1', '2', '1']);
      });

      test('a full ride: go, here, find, finish, reached', () async {
        final id = (await post(leader)).party.id;
        await expectLater(
          endpoints.party.go(leader.as, id),
          failsWith('one more person'),
        );
        final sanaId = (await join(sana, id)).me.id;
        await join(ravi, id);

        final events = <PartyEvent>[];
        final sub = endpoints.live.party(sana.as, id).listen(events.add);
        await Future<void>.delayed(const Duration(milliseconds: 300));

        await endpoints.party.go(leader.as, id);
        expect((await endpoints.party.get(sana.as, id)).share, 60);
        final colours = {
          for (final p in [leader, sana, ravi])
            (await endpoints.party.get(p.as, id)).colorIndex,
        };
        expect(colours, hasLength(1));
        expect(colours.single, isNotNull);

        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.find(leader.as, id, sanaId);
        await expectLater(
          endpoints.party.startRide(leader.as, id),
          failsWith("Ravi hasn't checked in"),
        );
        await endpoints.party.imHere(ravi.as, id);
        await endpoints.party.startRide(leader.as, id);
        await expectLater(
          endpoints.party.leave(sana.as, id),
          failsWith('ride has started'),
        );
        await expectLater(
          endpoints.party.finish(sana.as, id),
          failsWith('Only the leader'),
        );
        await expectLater(
          endpoints.ride.summary(sana.as, id),
          failsWith('when the ride is finished'),
        );
        await endpoints.party.finish(leader.as, id);
        final summary = await endpoints.ride.summary(sana.as, id);
        expect(summary.people, 3);
        expect(summary.share, 60);
        expect(summary.savedEach, 120);
        await expectLater(
          endpoints.chat.send(sana.as, id, 'bye'),
          failsWith('ended'),
        );
        expect(await endpoints.chat.list(sana.as, id), isNotEmpty);

        // Everyone who rode gets the ride, even if they forget to tap Reached.
        await endpoints.party.reached(sana.as, id);
        final after = await endpoints.party.get(leader.as, id);
        expect(after.members.map((m) => m.rides), [1, 1, 1]);

        await Future<void>.delayed(const Duration(milliseconds: 300));
        await sub.cancel();
        expect(
          events.map((e) => e.type),
          containsAllInOrder([
            PartyEventType.connected,
            PartyEventType.go,
            PartyEventType.here,
            PartyEventType.find,
            PartyEventType.riding,
            PartyEventType.done,
            PartyEventType.reached,
          ]),
        );

        // It stays on screen until dismissed, then a new party can start.
        expect((await endpoints.party.current(sana.as))?.party.id, id);
        await endpoints.party.dismiss(sana.as, id);
        expect(await endpoints.party.current(sana.as), isNull);
        await post(sana);
      });
    },
  );

  withServerpod('Given phone sign-in', (base, endpoints) {
    setUpAll(() {
      AuthServices.set(
        tokenManagerBuilders: [JwtConfigFromPasswords()],
      );
    });

    test('the demo code signs up once per number', () async {
      final a = await endpoints.phoneAuth.verifyCode(
        base,
        '98765 43210',
        '1234',
      );
      final b = await endpoints.phoneAuth.verifyCode(
        base,
        '+919876543210',
        '1234',
      );
      expect(a.authUserId, b.authUserId);
    });

    test('a wrong code or number is refused', () async {
      await expectLater(
        endpoints.phoneAuth.verifyCode(base, '9876543210', '0000'),
        failsWith("isn't right"),
      );
      await expectLater(
        endpoints.phoneAuth.requestCode(base, '12345'),
        failsWith('10-digit'),
      );
    });

    test('signed-out callers are refused', () async {
      await expectLater(
        endpoints.party.places(base),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('people near each other share one pickup point', () async {
      final spots = await seeded(base);
      final sana = await signUp(base, 'Sana');
      final ravi = await signUp(base, 'Ravi');
      // About 200 m apart, and well away from every listed pickup.
      final a = await endpoints.party.pickupAt(sana.as, 17.4400, 78.3480);
      final b = await endpoints.party.pickupAt(ravi.as, 17.4415, 78.3490);
      expect(b.id, a.id);
      expect(a.name, startsWith('Near '));
      expect(spots.placeId, isNot(a.id));
      final listed = await endpoints.party.places(sana.as);
      expect(listed.map((p) => p.id), isNot(contains(a.id)));
    });

    test('a pickup outside Hyderabad is refused', () async {
      await seeded(base);
      final sana = await signUp(base, 'Sana');
      await expectLater(
        endpoints.party.pickupAt(sana.as, 28.61, 77.20),
        failsWith('Hyderabad'),
      );
    });

    test('a group keeps its own board', () async {
      final spots = await seeded(base);
      final sana = await signUp(base, 'Sana');
      final ravi = await signUp(base, 'Ravi');
      final group = await endpoints.party.createGroup(
        sana.as,
        name: 'Classroom 204 ${const Uuid().v4().substring(0, 8)}',
        lat: 17.4375,
        lng: 78.4483,
      );
      final party = await endpoints.party.create(
        sana.as,
        placeId: group.id!,
        dropLat: spots.kothaguda.lat,
        dropLng: spots.kothaguda.lng,
        vehicle: VehicleType.suv,
        joinMode: JoinMode.instant,
        womenOnly: false,
        showExactDrop: false,
        quotedFare: 300,
        leavesInMinutes: 10,
        etaMinutes: 0,
      );
      // Someone who scanned the code finds it there, and only there.
      expect((await endpoints.party.place(ravi.as, group.id!)).group, isTrue);
      Future<Iterable<int>> found(int placeId) async =>
          (await endpoints.party.search(
            ravi.as,
            placeId: placeId,
            destLat: spots.kothaguda.lat,
            destLng: spots.kothaguda.lng,
            radiusM: 500,
            etaMinutes: 0,
          )).map((p) => p.id);
      expect(await found(group.id!), [party.party.id]);
      expect(await found(spots.placeId), isNot(contains(party.party.id)));
      // Standing at the same spot without the code never lands in the group.
      final near = await endpoints.party.pickupAt(ravi.as, 17.4375, 78.4483);
      expect(near.id, isNot(group.id));
    });

    test('quick phrases work without a Gnani key', () async {
      final spots = await seeded(base);
      final sana = await signUp(base, 'Sana');
      final clip = await endpoints.voice.phrase(
        sana.as,
        PhraseKey.goTo,
        AppLanguage.te,
        areaId: spots.kothaguda.id,
      );
      expect(clip.text, contains('Kothaguda Junction'));
      expect(clip.audio, isNull);
    });
  });
}
