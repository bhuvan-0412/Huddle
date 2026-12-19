import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:huddle_client/huddle_client.dart';

/// Whether live updates are reaching this phone.
final liveLink = LiveLink();

/// True while updates can't arrive. A short drop that mends itself is not
/// worth showing, but a phone that says it has no network is shown at once.
class LiveLink extends ValueNotifier<bool> {
  LiveLink() : super(false);

  final _lost = <Object>{};
  final _restored = StreamController<void>.broadcast();
  Timer? _notice;
  var _offline = false;

  /// Fires when the phone gets its network back.
  Stream<void> get restored => _restored.stream;

  void network(bool connected) {
    final back = connected && _offline;
    _offline = !connected;
    if (back) _restored.add(null);
    _update();
  }

  void lost(Object stream) {
    _lost.add(stream);
    _update();
  }

  void found(Object stream) {
    _lost.remove(stream);
    _update();
  }

  void _update() {
    if (_offline) {
      value = true;
    } else if (_lost.isEmpty) {
      _notice?.cancel();
      _notice = null;
      value = false;
    } else if (!value) {
      _notice ??= Timer(const Duration(seconds: 2), () {
        _notice = null;
        value = _offline || _lost.isNotEmpty;
      });
    }
  }
}

/// Keeps a live stream open, reconnecting with growing pauses, or at once when
/// the phone gets its network back. The server opens each stream with a
/// `connected` event, which is the cue to reload state.
/// A [HuddleException] means access has ended, so it is passed on.
Stream<PartyEvent> keepAlive(
  Stream<PartyEvent> Function() open, {
  LiveLink? link,
}) {
  final state = link ?? liveLink;
  final key = Object();
  late final StreamController<PartyEvent> events;
  StreamSubscription<PartyEvent>? source;
  StreamSubscription<void>? back;
  Timer? retry;
  var pause = 1;

  void connect() {
    void reconnect() {
      if (events.isClosed || (retry?.isActive ?? false)) return;
      state.lost(key);
      retry = Timer(Duration(seconds: pause), connect);
      pause = min(pause * 2, 10);
    }

    source = open().listen(
      (event) {
        pause = 1;
        state.found(key);
        events.add(event);
      },
      onError: (Object error, StackTrace stack) {
        if (error is HuddleException) {
          state.found(key);
          unawaited(back?.cancel());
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
    onListen: () {
      back = state.restored.listen((_) {
        // The old connection may look open for a long time after a drop.
        retry?.cancel();
        unawaited(source?.cancel());
        pause = 1;
        connect();
      });
      connect();
    },
    onCancel: () {
      retry?.cancel();
      state.found(key);
      unawaited(back?.cancel());
      return source?.cancel();
    },
  );
  return events.stream;
}
