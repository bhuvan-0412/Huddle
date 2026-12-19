import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../client.dart';
import '../../core/material.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';

/// Opens another app to book. Huddle never books a ride itself.
enum RideApp {
  uber('Uber'),
  ola('Ola'),
  rapido('Rapido');

  const RideApp(this.label);

  final String label;

  Uri link(PartyView party) => switch (this) {
    uber => Uri.https('m.uber.com', '/ul/', {
      'action': 'setPickup',
      'pickup[latitude]': '${party.place.lat}',
      'pickup[longitude]': '${party.place.lng}',
      'pickup[nickname]': party.place.name,
      'dropoff[latitude]': '${party.dropLat}',
      'dropoff[longitude]': '${party.dropLng}',
      'dropoff[nickname]': party.dropLabel,
    }),
    ola => Uri.https('book.olacabs.com', '/', {
      'lat': '${party.place.lat}',
      'lng': '${party.place.lng}',
      'drop_lat': '${party.dropLat}',
      'drop_lng': '${party.dropLng}',
    }),
    // Rapido has no public link for a trip, so this opens the app's page.
    rapido => Uri.https('play.google.com', '/store/apps/details', {
      'id': 'com.rapido.passenger',
    }),
  };

  Future<void> open(PartyView party) async {
    final opened = await launchUrl(
      link(party),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      throw HuddleException(message: "Couldn't open $label on this phone.");
    }
  }
}

/// Sends the trip page to the emergency contact, or to anyone.
Future<void> showShareTrip(BuildContext context, int partyId) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ShareTrip(partyId: partyId),
    );

class _ShareTrip extends ConsumerWidget {
  const _ShareTrip({required this.partyId});

  final int partyId;

  Future<String> _message() async {
    final link = await client.party.tripLink(partyId);
    return "I'm sharing a ride with Huddle. Follow my trip until I reach: "
        '$link';
  }

  Future<void> _text(String contact) async {
    // Apple's Messages app wants & before the body.
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final body = Uri.encodeComponent(await _message());
    final sms = Uri.parse('sms:$contact${apple ? '&' : '?'}body=$body');
    if (!await launchUrl(sms)) {
      throw HuddleException(
        message: "Couldn't open messages. Share it another way.",
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final contact = ref.watch(profileProvider).value?.emergencyContact ?? '';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Share your trip', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'They see where you are headed, the last 4 digits of the number '
              'plate and whether you have arrived. It keeps updating until you '
              "tap I've reached, and names nobody else.",
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (contact.isNotEmpty) ...[
              ActionButton(
                label: 'Text my emergency contact',
                icon: Icons.sms_outlined,
                onPressed: () => _text(contact),
              ),
              const SizedBox(height: 8),
            ],
            ActionButton(
              label: 'Share another way',
              icon: Icons.share_outlined,
              outlined: true,
              onPressed: () async =>
                  SharePlus.instance.share(ShareParams(text: await _message())),
            ),
          ],
        ),
      ),
    );
  }
}
