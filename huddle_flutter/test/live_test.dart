import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:huddle/main.dart';
import 'package:huddle/providers/live.dart';

void main() {
  final hello = PartyEvent(type: PartyEventType.connected, partyId: 1);

  testWidgets('a drop shows a notice, then reconnects by itself', (
    tester,
  ) async {
    final link = LiveLink();
    final opened = <StreamController<PartyEvent>>[];
    final got = <PartyEvent>[];
    final sub = keepAlive(link: link, () {
      opened.add(StreamController());
      return opened.last.stream;
    }).listen(got.add);
    await tester.pumpWidget(
      MaterialApp(
        home: WithConnectionNotice(link: link, child: const Text('Home')),
      ),
    );
    opened.last.add(hello);
    await tester.pump();
    expect(find.textContaining('Connection lost'), findsNothing);

    opened.last.addError(Exception('offline'));
    // Reconnects after a second but hears nothing.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(opened, hasLength(2));
    expect(find.textContaining('Connection lost'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.textContaining('Connection lost'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    opened.last.add(hello);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Connection lost'), findsNothing);
    expect(got, hasLength(2));
    unawaited(sub.cancel());
    await tester.pump();
  });

  testWidgets('network loss shows at once and its return reconnects at once', (
    tester,
  ) async {
    final link = LiveLink();
    var opens = 0;
    final sub = keepAlive(link: link, () {
      opens++;
      return Stream.multi((c) => c.add(hello));
    }).listen((_) {});
    await tester.pump();
    link.network(false);
    expect(link.value, isTrue);
    link.network(true);
    await tester.pump();
    expect(link.value, isFalse);
    expect(opens, 2);
    unawaited(sub.cancel());
    await tester.pump();
  });
}
