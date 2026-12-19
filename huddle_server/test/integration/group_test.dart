import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

Matcher failsWith(String part) => throwsA(
  isA<HuddleException>().having((e) => e.message, 'message', contains(part)),
);

void main() {
  withServerpod(
    'Groups',
    rollbackDatabase: RollbackDatabase.disabled,
    (base, endpoints) {
      late Person lead;
      late Person sana;
      late Person ravi;
      late ({int placeId, Area kothaguda, Area garden, Area begumpet}) spots;
      late Place group;

      setUp(() async {
        spots = await seeded(base);
        lead = await signUp(base, 'Lead');
        sana = await signUp(base, 'Sana', gender: Gender.female);
        ravi = await signUp(base, 'Ravi', gender: Gender.male);
        group = await endpoints.party.createGroup(
          lead.as,
          name: 'Class ${DateTime.now().microsecondsSinceEpoch}',
          lat: 17.4375,
          lng: 78.4483,
        );
        await endpoints.party.placeByCode(sana.as, group.code!);
        await endpoints.party.placeByCode(ravi.as, group.code!);
      });

      Future<PartyDetail> start(
        Person who, {
        bool womenOnly = false,
      }) => endpoints.party.create(
        who.as,
        placeId: group.id!,
        dropLat: spots.kothaguda.lat,
        dropLng: spots.kothaguda.lng,
        vehicle: VehicleType.cab,
        joinMode: JoinMode.instant,
        womenOnly: womenOnly,
        showExactDrop: false,
        leavesInMinutes: 10,
        etaMinutes: 0,
        quotedFare: 200,
      );

      Future<void> goTo(Person who, Area area) => endpoints.group.setGoing(
        who.as,
        group.id!,
        area.lat,
        area.lng,
      );

      Future<AreaGoing?> seen(Person who, Area area) async =>
          (await endpoints.group.going(
            who.as,
            group.id!,
          )).where((r) => r.area.id == area.id).firstOrNull;

      Future<void> close() async {
        final session = base.build();
        final now = await Place.db.findById(session, group.id!);
        await Place.db.updateRow(
          session,
          now!.copyWith(
            closesAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        );
      }

      test('mine lists open groups the caller opened, and no others', () async {
        Future<Iterable<int?>> mine(Person p) async =>
            (await endpoints.group.mine(p.as)).map((g) => g.id);
        final stranger = await signUp(base, 'Stranger');
        expect(await mine(sana), [group.id]);
        expect(await mine(stranger), isEmpty);
        await close();
        expect(await mine(sana), isEmpty);
      });

      test('counts people by area, own area first, with no names', () async {
        await goTo(lead, spots.kothaguda);
        await goTo(ravi, spots.kothaguda);
        await goTo(sana, spots.begumpet);
        final rows = await endpoints.group.going(sana.as, group.id!);
        expect(rows.map((r) => r.area.id), [
          spots.begumpet.id,
          spots.kothaguda.id,
        ]);
        expect(rows.map((r) => r.waiting), [1, 2]);
        expect(rows.map((r) => r.mine), [true, false]);
        expect(
          rows.first.toJsonForProtocol().keys.toSet().difference({
            '__className__',
            'area',
            'waiting',
            'openSeats',
            'mine',
          }),
          isEmpty,
        );
        // Changing your mind moves you, it does not count you twice.
        await goTo(sana, spots.kothaguda);
        expect((await seen(lead, spots.kothaguda))!.waiting, 3);
        expect(await seen(lead, spots.begumpet), isNull);
      });

      test('joining, saying no, and 45 minutes each stop the count', () async {
        await goTo(lead, spots.kothaguda);
        await goTo(sana, spots.kothaguda);
        await goTo(ravi, spots.kothaguda);
        final party = await start(lead);
        var row = (await seen(ravi, spots.kothaguda))!;
        expect((row.waiting, row.openSeats), (2, 3));

        await endpoints.party.join(
          sana.as,
          party.party.id,
          etaMinutes: 0,
          destLat: spots.kothaguda.lat,
          destLng: spots.kothaguda.lng,
          radiusM: 500,
        );
        row = (await seen(ravi, spots.kothaguda))!;
        expect((row.waiting, row.openSeats), (1, 2));

        await endpoints.group.notGoing(ravi.as, group.id!);
        expect((await seen(ravi, spots.kothaguda))!.waiting, 0);

        await goTo(ravi, spots.begumpet);
        final session = base.build();
        final mine = await GroupGoing.db.findFirstRow(
          session,
          where: (t) =>
              t.placeId.equals(group.id!) & t.areaId.equals(spots.begumpet.id!),
        );
        await GroupGoing.db.updateRow(
          session,
          mine!.copyWith(
            updatedAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 46),
            ),
          ),
        );
        expect(await seen(ravi, spots.begumpet), isNull);
      });

      test('a women-only party adds no seats to what a man sees', () async {
        await goTo(ravi, spots.kothaguda);
        await start(sana, womenOnly: true);
        expect((await seen(ravi, spots.kothaguda))!.openSeats, 0);
        final other = await signUp(base, 'Asha', gender: Gender.female);
        await endpoints.party.placeByCode(other.as, group.code!);
        expect((await seen(other, spots.kothaguda))!.openSeats, 3);
      });

      test('someone without the code is refused', () async {
        final stranger = await signUp(base, 'Outsider');
        await expectLater(
          endpoints.group.going(stranger.as, group.id!),
          failsWith("doesn't open anything"),
        );
        await expectLater(
          goTo(stranger, spots.kothaguda),
          failsWith("doesn't open anything"),
        );
      });

      test('everyone watching hears when someone chooses an area', () async {
        final heard = endpoints.live
            .place(sana.as, group.id!)
            .firstWhere((e) => e.type == PartyEventType.waiting)
            .timeout(const Duration(seconds: 5));
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await goTo(ravi, spots.kothaguda);
        expect((await heard).message, isNull);
      });

      test('impact adds up shared rides and answers, once each', () async {
        Future<GroupImpact> impact() =>
            endpoints.group.impact(ravi.as, group.id!);
        Future<int> ride() async {
          final id = (await start(lead)).party.id;
          await endpoints.party.join(
            sana.as,
            id,
            etaMinutes: 0,
            destLat: spots.kothaguda.lat,
            destLng: spots.kothaguda.lng,
            radiusM: 500,
          );
          return id;
        }

        expect((await impact()).rides, 0);
        final id = await ride();
        await expectLater(
          endpoints.ride.feedback(sana.as, id, true),
          failsWith('after a shared ride'),
        );
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        expect((await impact()).rides, 0);
        await endpoints.party.startRide(lead.as, id);
        await endpoints.party.finish(lead.as, id);
        expect((await endpoints.ride.summary(sana.as, id)).again, isNull);
        await endpoints.ride.feedback(lead.as, id, true);
        await endpoints.ride.feedback(sana.as, id, true);
        await endpoints.ride.feedback(sana.as, id, false);
        expect((await endpoints.ride.summary(sana.as, id)).again, isFalse);
        final now = await impact();
        expect(
          [now.rides, now.people, now.saved, now.answers, now.again],
          [1, 2, 200, 2, 1],
        );
        // Only riders may answer, and only people in the group may look.
        await expectLater(
          endpoints.ride.feedback(ravi.as, id, true),
          throwsA(isA<HuddleException>()),
        );
        final stranger = await signUp(base, 'Stranger');
        await expectLater(
          endpoints.group.impact(stranger.as, group.id!),
          throwsA(isA<HuddleException>()),
        );
      });

      test('a party carries on after its group closes', () async {
        final id = (await start(lead)).party.id;
        await endpoints.party.join(
          sana.as,
          id,
          etaMinutes: 0,
          destLat: spots.kothaguda.lat,
          destLng: spots.kothaguda.lng,
          radiusM: 500,
        );
        await close();
        await expectLater(
          goTo(ravi, spots.kothaguda),
          failsWith('has ended'),
        );
        await endpoints.party.go(lead.as, id);
        await endpoints.party.imHere(lead.as, id);
        await endpoints.party.imHere(sana.as, id);
        await endpoints.party.startRide(lead.as, id);
        await endpoints.party.finish(lead.as, id);
        expect(
          (await endpoints.party.get(sana.as, id)).party.status,
          PartyStatus.done,
        );
      });
    },
  );
}
