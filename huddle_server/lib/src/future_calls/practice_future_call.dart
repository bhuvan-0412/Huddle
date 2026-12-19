import 'package:serverpod/serverpod.dart';

import '../business/practice.dart';

/// Schedules the timed actions of Practice Asha and Practice Ravi in a Demo
/// mode practice ride. Safe across restarts and concurrent execution.
class PracticeFutureCall extends FutureCall {
  Future<void> advance(Session session, int partyId, String step) async {
    await advancePractice(session, partyId, step);
  }
}
