import 'package:huddle_server/src/endpoints/phone_auth_endpoint.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  test('resolveDemoCode refuses missing password in production', () {
    expect(
      () => PhoneAuthEndpoint.resolveDemoCode(
        runMode: 'production',
        configured: null,
      ),
      throwsA(isA<HuddleException>()),
    );
    expect(
      () => PhoneAuthEndpoint.resolveDemoCode(
        runMode: 'production',
        configured: '   ',
      ),
      throwsA(isA<HuddleException>()),
    );
    expect(
      PhoneAuthEndpoint.resolveDemoCode(
        runMode: 'production',
        configured: '9876',
      ),
      '9876',
    );
    expect(
      PhoneAuthEndpoint.resolveDemoCode(
        runMode: 'development',
        configured: null,
      ),
      '1234',
    );
  });

  test('LoginRateLimiter blocks per phone and per address', () {
    final limiter = LoginRateLimiter(
      maxPerPhone: 2,
      maxPerAddress: 3,
      window: const Duration(minutes: 10),
    );
    final t0 = DateTime.utc(2026, 12, 20, 10);

    expect(limiter.isBlocked('+919000000001', '1.2.3.4', now: t0), isFalse);
    limiter.recordFailure('+919000000001', '1.2.3.4', now: t0);
    limiter.recordFailure('+919000000001', '1.2.3.4', now: t0);
    expect(limiter.isBlocked('+919000000001', '9.9.9.9', now: t0), isTrue);
    expect(limiter.isBlocked('+919000000002', '1.2.3.4', now: t0), isFalse);

    limiter.recordFailure('+919000000002', '1.2.3.4', now: t0);
    expect(limiter.isBlocked('+919000000003', '1.2.3.4', now: t0), isTrue);

    // Clears after window expires.
    final later = t0.add(const Duration(minutes: 11));
    expect(limiter.isBlocked('+919000000001', '1.2.3.4', now: later), isFalse);
  });
}
