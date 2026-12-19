import 'package:huddle_server/src/business/email_verify.dart';
import 'package:huddle_server/src/business/practice.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Round 2 Part E coverage',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('E1: last-seat race while going (openAtMeet)', () async {
        final s = await seeded(sessionBuilder);
        final lead = await signUp(sessionBuilder, 'RaceLead');
        final r1 = await signUp(sessionBuilder, 'Race1');
        final r2 = await signUp(sessionBuilder, 'Race2');
        final r3 = await signUp(sessionBuilder, 'Race3');

        final party = await endpoints.party.create(
          lead.as,
          placeId: s.placeId,
          dropLat: s.kothaguda.lat,
          dropLng: s.kothaguda.lng,
          vehicle: VehicleType.auto, // 3 seats total (2 free)
          joinMode: JoinMode.instant,
          womenOnly: false,
          showExactDrop: true,
          leavesInMinutes: 10,
          etaMinutes: 0,
          quotedFare: 180,
        );
        await endpoints.party.go(lead.as, party.party.id);

        final results = await Future.wait([
          for (final r in [r1, r2, r3])
            endpoints.party
                .join(
                  r.as,
                  party.party.id,
                  etaMinutes: 0,
                  destLat: s.kothaguda.lat,
                  destLng: s.kothaguda.lng,
                  radiusM: 1000,
                )
                .then((_) => true, onError: (_) => false),
        ]);
        expect(results.where((ok) => ok), hasLength(2));
        final after = await endpoints.party.get(lead.as, party.party.id);
        expect(after.members, hasLength(3));
      });

      test('E2: expired email code is refused', () async {
        final a = await signUp(sessionBuilder, 'ExpUser');
        await endpoints.profile.requestEmailCode(a.as, 'exp@iiit.ac.in');
        final row = await EmailCheck.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.profileId.equals(a.profile.id!),
        );
        await EmailCheck.db.updateRow(
          sessionBuilder.build(),
          row!.copyWith(
            expiresAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        );
        await expectLater(
          endpoints.profile.verifyEmailCode(a.as, 'exp@iiit.ac.in', '123456'),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              contains('expired'),
            ),
          ),
        );
      });

      test('a live server refuses email checks and the demo code', () async {
        final a = await signUp(sessionBuilder, 'LiveMode');
        // A code asked for in demo mode must not work on a live server either.
        await endpoints.profile.requestEmailCode(a.as, 'live@iiit.ac.in');
        demoCodesOffForTest = true;
        addTearDown(() => demoCodesOffForTest = false);
        final refused = throwsA(
          isA<HuddleException>().having(
            (e) => e.message,
            'message',
            "Email checks aren't switched on yet.",
          ),
        );
        await expectLater(
          endpoints.profile.requestEmailCode(a.as, 'live@iiit.ac.in'),
          refused,
        );
        await expectLater(
          endpoints.profile.verifyEmailCode(a.as, 'live@iiit.ac.in', '123456'),
          refused,
        );
      });

      test('practice riders who join after Go stay at Meet', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'EarlyGo');
        final id = (await endpoints.party.create(
          a.as,
          placeId: s.placeId,
          practice: true,
          dropLat: s.kothaguda.lat,
          dropLng: s.kothaguda.lng,
          vehicle: VehicleType.auto,
          joinMode: JoinMode.instant,
          womenOnly: false,
          showExactDrop: true,
          leavesInMinutes: 10,
          etaMinutes: 0,
          quotedFare: 180,
        )).party.id;
        await endpoints.party.go(a.as, id);
        final session = sessionBuilder.build();
        for (final step in [
          PracticeStep.joinAsha,
          PracticeStep.joinRavi,
        ]) {
          await advancePractice(session, id, step);
          final now = await endpoints.party.get(a.as, id);
          expect(now.party.status, PartyStatus.going);
        }
        await advancePractice(session, id, PracticeStep.hereAsha);
        await advancePractice(session, id, PracticeStep.hereRavi);
        await endpoints.party.imHere(a.as, id);
        await endpoints.party.startRide(a.as, id);
        await endpoints.party.finish(a.as, id);
        final done = await endpoints.party.get(a.as, id);
        expect(done.party.status, PartyStatus.done);
        expect(done.members, hasLength(3));
      });

      test('E3: demo run mode check returns false in production', () {
        expect(
          isDemoRunMode(sessionBuilder.build(), runMode: 'production'),
          isFalse,
        );
        expect(
          isDemoRunMode(sessionBuilder.build(), runMode: 'staging'),
          isFalse,
        );
      });

      test(
        'E4: fare change in practice ride resets check-ins and riders re-check in',
        () async {
          final s = await seeded(sessionBuilder);
          final a = await signUp(sessionBuilder, 'FareLead');
          final party = await endpoints.party.create(
            a.as,
            placeId: s.placeId,
            practice: true,
            dropLat: s.kothaguda.lat,
            dropLng: s.kothaguda.lng,
            vehicle: VehicleType.auto,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 180,
          );
          final session = sessionBuilder.build();
          await advancePractice(session, party.party.id, PracticeStep.joinAsha);
          await advancePractice(session, party.party.id, PracticeStep.joinRavi);
          await endpoints.party.go(a.as, party.party.id);
          await advancePractice(session, party.party.id, PracticeStep.hereAsha);
          await advancePractice(session, party.party.id, PracticeStep.hereRavi);

          await endpoints.party.updateFare(a.as, party.party.id, 210);
          final reset = await endpoints.party.get(a.as, party.party.id);
          expect(
            reset.members.where(
              (m) => m.practice && m.status == MemberStatus.here,
            ),
            isEmpty,
          );

          await advancePractice(session, party.party.id, PracticeStep.hereAsha);
          await advancePractice(session, party.party.id, PracticeStep.hereRavi);
          final again = await endpoints.party.get(a.as, party.party.id);
          expect(
            again.members.where(
              (m) => m.practice && m.status == MemberStatus.here,
            ),
            hasLength(2),
          );
        },
      );

      test(
        'E5: PublicMember and PartyView JSON never leak private fields',
        () async {
          final s = await seeded(sessionBuilder);
          final a = await signUp(
            sessionBuilder,
            'AnonAlias',
            gender: Gender.female,
          );
          final b = await signUp(sessionBuilder, 'ViewerE5');
          // Hide real name.
          await endpoints.profile.updateShownName(
            a.as,
            showUsername: true,
            displayName: 'ConfidentialRealName',
          );
          await endpoints.profile.requestEmailCode(a.as, 'secret@iiit.ac.in');
          await endpoints.profile.verifyEmailCode(
            a.as,
            'secret@iiit.ac.in',
            '123456',
          );

          final party = await endpoints.party.create(
            a.as,
            placeId: s.placeId,
            dropLat: s.kothaguda.lat,
            dropLng: s.kothaguda.lng,
            vehicle: VehicleType.auto,
            joinMode: JoinMode.instant,
            womenOnly: false,
            showExactDrop: true,
            leavesInMinutes: 10,
            etaMinutes: 0,
            quotedFare: 180,
          );
          await endpoints.party.join(
            b.as,
            party.party.id,
            etaMinutes: 0,
            destLat: s.kothaguda.lat,
            destLng: s.kothaguda.lng,
            radiusM: 1000,
          );
          final detail = await endpoints.party.get(b.as, party.party.id);
          final json = detail.toJson().toString();
          expect(json, isNot(contains(a.profile.phone)));
          expect(json, isNot(contains('secret@iiit.ac.in')));
          expect(json, isNot(contains('iiit.ac.in')));
          expect(json, isNot(contains(a.profile.emergencyContact)));
          expect(json, isNot(contains('female')));
          expect(json, isNot(contains('ConfidentialRealName')));
        },
      );
    },
  );
}
