import 'package:huddle_server/src/business/email_verify.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Round 2 regressions',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      Future<int> demoPlaceId() async {
        await seeded(sessionBuilder);
        final demo = await Place.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.demo.equals(true),
        );
        return demo!.id!;
      }

      Future<PartyDetail> createParty(
        TestSessionBuilder as, {
        required int placeId,
        required Area drop,
        JoinMode joinMode = JoinMode.instant,
        bool womenOnly = false,
        VehicleType vehicle = VehicleType.auto,
        int fare = 180,
      }) => endpoints.party.create(
        as,
        placeId: placeId,
        dropLat: drop.lat,
        dropLng: drop.lng,
        vehicle: vehicle,
        joinMode: joinMode,
        womenOnly: womenOnly,
        showExactDrop: true,
        leavesInMinutes: 10,
        etaMinutes: 0,
        quotedFare: fare,
      );

      test('A1: practice() sends no cancelled event on live.party', () async {
        final s = await seeded(sessionBuilder);
        final demoId = await demoPlaceId();
        final a = await signUp(sessionBuilder, 'LeadA1');
        final created = await createParty(
          a.as,
          placeId: demoId,
          drop: s.kothaguda,
        );

        final events = <PartyEvent>[];
        final sub = endpoints.live
            .party(a.as, created.party.id)
            .listen(events.add);
        await Future<void>.delayed(const Duration(milliseconds: 200));

        await endpoints.party.practice(a.as, created.party.id);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await sub.cancel();

        expect(
          events.where((e) => e.type == PartyEventType.cancelled),
          isEmpty,
        );
      });

      test(
        'A2: go() with 2+ people declines pending requester with message',
        () async {
          final s = await seeded(sessionBuilder);
          final lead = await signUp(sessionBuilder, 'LeadA2');
          final rider = await signUp(sessionBuilder, 'RiderA2');
          final waiter = await signUp(sessionBuilder, 'WaiterA2');

          final created = await createParty(
            lead.as,
            placeId: s.placeId,
            drop: s.kothaguda,
            joinMode: JoinMode.approve,
          );
          final joinReq = await endpoints.party.join(
            rider.as,
            created.party.id,
            etaMinutes: 0,
            destLat: s.kothaguda.lat,
            destLng: s.kothaguda.lng,
            radiusM: 1000,
          );
          await endpoints.party.approve(lead.as, joinReq.me.id);
          final waitReq = await endpoints.party.join(
            waiter.as,
            created.party.id,
            etaMinutes: 0,
            destLat: s.kothaguda.lat,
            destLng: s.kothaguda.lng,
            radiusM: 1000,
          );

          final events = <PartyEvent>[];
          final sub = endpoints.live
              .party(waiter.as, created.party.id)
              .listen(events.add);
          await Future<void>.delayed(const Duration(milliseconds: 200));

          await endpoints.party.go(lead.as, created.party.id);
          await Future<void>.delayed(const Duration(milliseconds: 200));
          await sub.cancel();

          final declined = events.where(
            (e) =>
                e.type == PartyEventType.declined &&
                e.memberId == waitReq.me.id &&
                (e.message ?? '').contains('party left'),
          );
          expect(declined, hasLength(1));
        },
      );

      test('B1: 20 parallel wrong codes lock out the right code', () async {
        final a = await signUp(sessionBuilder, 'RaceB1');
        await endpoints.profile.requestEmailCode(a.as, 'raceb1@iiit.ac.in');

        await Future.wait([
          for (var i = 0; i < 20; i++)
            endpoints.profile
                .verifyEmailCode(a.as, 'raceb1@iiit.ac.in', '000000')
                .then<void>((_) {}, onError: (_) {}),
        ]);

        await expectLater(
          endpoints.profile.verifyEmailCode(
            a.as,
            'raceb1@iiit.ac.in',
            '123456',
          ),
          throwsA(isA<HuddleException>()),
        );
      }, timeout: const Timeout(Duration(seconds: 30)));

      test(
        'B2: 10 parallel requests create one code & verify/remove keeps cooldown',
        () async {
          final a = await signUp(sessionBuilder, 'RaceB2');

          await Future.wait([
            for (var i = 0; i < 10; i++)
              endpoints.profile
                  .requestEmailCode(a.as, 'raceb2@iiit.ac.in')
                  .then<void>((_) {}, onError: (_) {}),
          ]);

          final rows = await EmailCheck.db.find(
            sessionBuilder.build(),
            where: (t) => t.profileId.equals(a.profile.id!),
          );
          expect(rows, hasLength(1));

          await endpoints.profile.verifyEmailCode(
            a.as,
            'raceb2@iiit.ac.in',
            '123456',
          );
          await endpoints.profile.removeEmail(a.as);
          await expectLater(
            endpoints.profile.requestEmailCode(a.as, 'raceb2@iiit.ac.in'),
            throwsA(isA<HuddleException>()),
          );
        },
        timeout: const Timeout(Duration(seconds: 30)),
      );

      test('B3: profile.save refuses already-completed profile', () async {
        final a = await signUp(sessionBuilder, 'DoneB3', gender: Gender.female);
        await expectLater(
          endpoints.profile.save(
            a.as,
            displayName: 'DoneB3',
            showUsername: false,
            gender: Gender.male,
            language: AppLanguage.en,
            emergencyContact: '9876543210',
          ),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              'Change this from your profile.',
            ),
          ),
        );
      });

      test('B4: fallback secret refused outside development/test', () {
        expect(
          () => emailCodeSecret(sessionBuilder.build(), runMode: 'production'),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              "Email checks aren't switched on yet.",
            ),
          ),
        );
      });

      test(
        'B6: updateDetails broadcasts profileUpdated when real name changes',
        () async {
          final s = await seeded(sessionBuilder);
          final a = await signUp(sessionBuilder, 'OldName');
          final created = await createParty(
            a.as,
            placeId: s.placeId,
            drop: s.kothaguda,
          );

          final events = <PartyEvent>[];
          final sub = endpoints.live
              .party(a.as, created.party.id)
              .listen(events.add);
          await Future<void>.delayed(const Duration(milliseconds: 200));

          await endpoints.profile.updateDetails(a.as, displayName: 'NewName');
          await Future<void>.delayed(const Duration(milliseconds: 200));
          await sub.cancel();

          expect(
            events.where((e) => e.type == PartyEventType.profileUpdated),
            hasLength(1),
          );
        },
      );
    },
  );
}
