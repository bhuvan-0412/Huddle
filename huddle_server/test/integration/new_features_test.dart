import 'package:huddle_server/src/business/practice.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('New features', (sessionBuilder, endpoints) {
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

    group('Solo start (Part 1)', () {
      test('solo go then start, and solo ride is not counted', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'SoloA');
        final b = await signUp(sessionBuilder, 'SoloB');

        final created = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        await endpoints.party.go(a.as, created.party.id);
        final atMeet = await endpoints.party.get(a.as, created.party.id);
        expect(atMeet.party.status, PartyStatus.going);
        expect(atMeet.party.openAtMeet, isTrue);

        // Board still shows the solo openAtMeet party.
        final boardAtMeet = await endpoints.party.board(b.as, s.placeId);
        expect(boardAtMeet.map((p) => p.id), contains(created.party.id));

        await endpoints.party.startRide(a.as, created.party.id);
        final boardAfterStart = await endpoints.party.board(b.as, s.placeId);
        expect(
          boardAfterStart.map((p) => p.id),
          isNot(contains(created.party.id)),
        );

        await endpoints.party.finish(a.as, created.party.id);
        await endpoints.party.reached(a.as, created.party.id);
        await endpoints.party.dismiss(a.as, created.party.id);

        // Next party shows 0 rides for SoloA.
        final next = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        expect(next.me.rides, 0);
      });

      test('stranger joins while open at Meet and must check in', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'Leader');
        final b = await signUp(sessionBuilder, 'Joiner');

        final created = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        await endpoints.party.go(a.as, created.party.id);
        await endpoints.party.join(
          b.as,
          created.party.id,
          etaMinutes: 0,
          destLat: s.kothaguda.lat,
          destLng: s.kothaguda.lng,
          radiusM: 1000,
        );

        // Cannot start until Joiner checks in.
        await expectLater(
          endpoints.party.startRide(a.as, created.party.id),
          throwsA(isA<HuddleException>()),
        );
        await endpoints.party.imHere(b.as, created.party.id);
        await endpoints.party.startRide(a.as, created.party.id);
        final riding = await endpoints.party.get(a.as, created.party.id);
        expect(riding.party.status, PartyStatus.riding);
        expect(riding.party.openAtMeet, isFalse);
      });

      test(
        'pending request survives solo go and can be accepted at Meet',
        () async {
          final s = await seeded(sessionBuilder);
          final a = await signUp(sessionBuilder, 'Approver');
          final b = await signUp(sessionBuilder, 'Requester');

          final created = await createParty(
            a.as,
            placeId: s.placeId,
            drop: s.kothaguda,
            joinMode: JoinMode.approve,
          );
          final req = await endpoints.party.join(
            b.as,
            created.party.id,
            etaMinutes: 0,
            destLat: s.kothaguda.lat,
            destLng: s.kothaguda.lng,
            radiusM: 1000,
          );
          await endpoints.party.go(a.as, created.party.id);
          final detail = await endpoints.party.get(a.as, created.party.id);
          expect(detail.requests, hasLength(1));

          await endpoints.party.approve(a.as, req.me.id);
          final after = await endpoints.party.get(a.as, created.party.id);
          expect(after.members, hasLength(2));
          expect(after.requests, isEmpty);
        },
      );

      test('women-only solo party stays invisible to men', () async {
        final s = await seeded(sessionBuilder);
        final w = await signUp(sessionBuilder, 'Woman', gender: Gender.female);
        final m = await signUp(sessionBuilder, 'Man', gender: Gender.male);

        final created = await createParty(
          w.as,
          placeId: s.placeId,
          drop: s.kothaguda,
          womenOnly: true,
        );
        await endpoints.party.go(w.as, created.party.id);
        expect(await endpoints.party.board(m.as, s.placeId), isEmpty);
      });

      test('wait works while openAtMeet', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'Waiter');

        final created = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        await endpoints.party.go(a.as, created.party.id);
        final before = (await endpoints.party.get(
          a.as,
          created.party.id,
        )).party.leavesAt;
        await endpoints.party.wait(a.as, created.party.id, 3);
        final after = (await endpoints.party.get(
          a.as,
          created.party.id,
        )).party.leavesAt;
        expect(after.isAfter(before), isTrue);
      });
    });

    group('Practice ride (Part 2)', () {
      Future<int> demoPlaceId() async {
        await seeded(sessionBuilder);
        final demo = await Place.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.demo.equals(true),
        );
        return demo!.id!;
      }

      test('refused at normal pickup and for non-leader', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'P1');
        final b = await signUp(sessionBuilder, 'P2');

        final normal = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        await expectLater(
          endpoints.party.practice(a.as, normal.party.id),
          throwsA(isA<HuddleException>()),
        );
        await expectLater(
          endpoints.party.practice(b.as, normal.party.id),
          throwsA(isA<HuddleException>()),
        );
      });

      test(
        'full practice ride via step function, hidden from others, no history',
        () async {
          final s = await seeded(sessionBuilder);
          final demoId = await demoPlaceId();
          final a = await signUp(sessionBuilder, 'Practiser');
          final other = await signUp(sessionBuilder, 'Stranger');

          final created = await createParty(
            a.as,
            placeId: demoId,
            drop: s.kothaguda,
          );
          final started = await endpoints.party.practice(
            a.as,
            created.party.id,
          );
          expect(started.party.practice, isTrue);

          // Hidden from others' board and join refuses it.
          expect(await endpoints.party.board(other.as, demoId), isEmpty);
          await expectLater(
            endpoints.party.join(
              other.as,
              created.party.id,
              etaMinutes: 0,
              destLat: s.kothaguda.lat,
              destLng: s.kothaguda.lng,
              radiusM: 1000,
            ),
            throwsA(isA<HuddleException>()),
          );

          final session = sessionBuilder.build();
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.joinAsha,
          );
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.joinRavi,
          );
          final gathered = await endpoints.party.get(a.as, created.party.id);
          expect(gathered.members, hasLength(3));
          expect(
            gathered.members.where((m) => m.practice),
            hasLength(2),
          );

          await endpoints.party.go(a.as, created.party.id);
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.hereAsha,
          );
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.hereRavi,
          );
          await endpoints.party.startRide(a.as, created.party.id);
          await endpoints.party.finish(a.as, created.party.id);
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.reachedAsha,
          );
          await advancePractice(
            session,
            created.party.id,
            PracticeStep.reachedRavi,
          );
          await endpoints.party.reached(a.as, created.party.id);
          await endpoints.party.dismiss(a.as, created.party.id);

          // No history added from practice rides.
          final next = await createParty(
            a.as,
            placeId: demoId,
            drop: s.kothaguda,
          );
          expect(next.me.rides, 0);
        },
      );

      test('leader leaving cancels practice party', () async {
        final s = await seeded(sessionBuilder);
        final demoId = await demoPlaceId();
        final a = await signUp(sessionBuilder, 'Leaver');

        final created = await createParty(
          a.as,
          placeId: demoId,
          drop: s.kothaguda,
        );
        await endpoints.party.practice(a.as, created.party.id);
        await advancePractice(
          sessionBuilder.build(),
          created.party.id,
          PracticeStep.joinAsha,
        );
        await endpoints.party.leave(a.as, created.party.id);
        final row = await Party.db.findById(
          sessionBuilder.build(),
          created.party.id,
        );
        expect(row!.status, PartyStatus.cancelled);
      });
    });

    group('Profile updates (Part 3)', () {
      test('each update changes only its own columns', () async {
        final a = await signUp(
          sessionBuilder,
          'Original',
          gender: Gender.female,
          language: AppLanguage.hi,
        );
        final afterContact = await endpoints.profile.updateEmergencyContact(
          a.as,
          emergencyContact: '9876543210',
        );
        expect(afterContact.emergencyContact, '+919876543210');
        expect(afterContact.displayName, 'Original');
        expect(afterContact.gender, Gender.female);
        expect(afterContact.language, AppLanguage.hi);

        final afterLang = await endpoints.profile.updateDetails(
          a.as,
          language: AppLanguage.te,
        );
        expect(afterLang.language, AppLanguage.te);
        expect(afterLang.displayName, 'Original');
        expect(afterLang.emergencyContact, '+919876543210');
      });

      test(
        'nickname and gender changes refused during an active party',
        () async {
          final s = await seeded(sessionBuilder);
          final a = await signUp(sessionBuilder, 'Busy', gender: Gender.female);
          await createParty(a.as, placeId: s.placeId, drop: s.kothaguda);
          await expectLater(
            endpoints.profile.newNickname(a.as),
            throwsA(
              isA<HuddleException>().having(
                (e) => e.message,
                'message',
                'Finish your ride first.',
              ),
            ),
          );
          await expectLater(
            endpoints.profile.updateDetails(a.as, gender: Gender.male),
            throwsA(isA<HuddleException>()),
          );
        },
      );
    });

    group('Email verification (Part 4)', () {
      test('happy path and only boolean exposed to others', () async {
        final s = await seeded(sessionBuilder);
        final a = await signUp(sessionBuilder, 'EmailA');
        final b = await signUp(sessionBuilder, 'EmailB');

        final isDemo = await endpoints.profile.requestEmailCode(
          a.as,
          'Sana@IIIT.AC.IN',
        );
        expect(isDemo, isTrue);

        final verified = await endpoints.profile.verifyEmailCode(
          a.as,
          'sana@iiit.ac.in',
          '123456',
        );
        expect(verified.verifiedEmail, 'sana@iiit.ac.in');
        expect(verified.emailVerifiedAt, isNotNull);

        final p = await createParty(
          a.as,
          placeId: s.placeId,
          drop: s.kothaguda,
        );
        final board = await endpoints.party.board(b.as, s.placeId);
        final view = board.firstWhere((v) => v.id == p.party.id);
        expect(view.leaderEmailVerified, isTrue);
        expect(view.toJson().toString(), isNot(contains('iiit.ac.in')));
      });

      test('wrong code locks out after 5 attempts', () async {
        final a = await signUp(sessionBuilder, 'LockA');
        await endpoints.profile.requestEmailCode(a.as, 'lock@iiit.ac.in');
        for (var i = 0; i < 5; i++) {
          await expectLater(
            endpoints.profile.verifyEmailCode(
              a.as,
              'lock@iiit.ac.in',
              '000000',
            ),
            throwsA(isA<HuddleException>()),
          );
        }
        await expectLater(
          endpoints.profile.verifyEmailCode(
            a.as,
            'lock@iiit.ac.in',
            '123456',
          ),
          throwsA(isA<HuddleException>()),
        );
      });

      test('free provider refused and resend cooldown enforced', () async {
        final a = await signUp(sessionBuilder, 'RateA');
        await expectLater(
          endpoints.profile.requestEmailCode(a.as, 'user@gmail.com'),
          throwsA(isA<HuddleException>()),
        );
        await endpoints.profile.requestEmailCode(a.as, 'user@college.edu');
        await expectLater(
          endpoints.profile.requestEmailCode(a.as, 'user@college.edu'),
          throwsA(isA<HuddleException>()),
        );
      });

      test('duplicate email refused only after correct code', () async {
        final a = await signUp(sessionBuilder, 'DupA');
        final b = await signUp(sessionBuilder, 'DupB');
        await endpoints.profile.requestEmailCode(a.as, 'dup@iiit.ac.in');
        await endpoints.profile.verifyEmailCode(
          a.as,
          'dup@iiit.ac.in',
          '123456',
        );

        // Request succeeds (does not reveal email exists).
        await endpoints.profile.requestEmailCode(b.as, 'dup@iiit.ac.in');
        // Wrong code reports wrong code, not duplicate.
        await expectLater(
          endpoints.profile.verifyEmailCode(
            b.as,
            'dup@iiit.ac.in',
            '000000',
          ),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              contains("code isn't right"),
            ),
          ),
        );
        // Correct code reveals duplicate.
        await expectLater(
          endpoints.profile.verifyEmailCode(
            b.as,
            'dup@iiit.ac.in',
            '123456',
          ),
          throwsA(
            isA<HuddleException>().having(
              (e) => e.message,
              'message',
              contains('already verified'),
            ),
          ),
        );
      });
    });
  });
}
