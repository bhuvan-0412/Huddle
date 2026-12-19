import 'package:huddle_client/huddle_client.dart';

import '../../core/material.dart';
import '../../widgets/common.dart';
import 'chat_panel.dart';

/// The party chat on its own screen, from Go onwards.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.party});

  final PartyView party;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PhoneBar(title: const Text('Party chat')),
    body: PhoneWidth(
      child: ChatPanel(
        partyId: party.id,
        readOnly: party.status == PartyStatus.done,
      ),
    ),
  );
}
