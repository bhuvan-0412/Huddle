import 'dart:async';
import 'dart:math';

import 'package:huddle_client/huddle_client.dart';

/// Keeps a live stream open, reconnecting with growing pauses. The server opens
/// each stream with a `connected` event, which is the cue to reload state.
/// A [HuddleException] means access has ended, so it is passed on.
Stream<PartyEvent> keepAlive(Stream<PartyEvent> Function() open) {
  late final StreamController<PartyEvent> events;
  StreamSubscription<PartyEvent>? source;
  Timer? retry;
  var pause = 1;

  void connect() {
    void reconnect() {
      if (events.isClosed || (retry?.isActive ?? false)) return;
      retry = Timer(Duration(seconds: pause), connect);
      pause = min(pause * 2, 10);
    }

    source = open().listen(
      (event) {
        pause = 1;
        events.add(event);
      },
      onError: (Object error, StackTrace stack) {
        if (error is HuddleException) {
          events.addError(error, stack);
          unawaited(events.close());
        } else {
          // Offline, or the server restarted.
          reconnect();
        }
      },
      onDone: reconnect,
      cancelOnError: true,
    );
  }

  // A controller rather than async*, so cancelling closes the connection at
  // once and the board's live count drops straight away.
  events = StreamController(
    onListen: connect,
    onCancel: () {
      retry?.cancel();
      return source?.cancel();
    },
  );
  return events.stream;
}
