import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/board.dart';
import '../../providers/groups.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';
import '../../widgets/pickup_sheet.dart';

/// The pickup board for a projector or a screen at the stop. Everyone in the
/// room joins the same board by scanning the code. Also opens with `?board`.
class BigBoardScreen extends ConsumerWidget {
  const BigBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pickup = ref.watch(pickupProvider);
    final place = pickup.value;
    final dark = Theme.of(
      context,
    ).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final text = Theme.of(context).textTheme;
    if (place == null) {
      return Scaffold(
        body: pickup.hasError
            ? StateMessage.error(
                pickup.error!,
                () => ref.invalidate(pickupProvider),
              )
            : pickup.isLoading
            ? const LoadingRows()
            : Center(
                child: FilledButton(
                  onPressed: () => showPickupSheet(context, ref),
                  child: const Text('Choose a pickup'),
                ),
              ),
      );
    }
    final board = ref.watch(boardProvider(place.id!));
    final banner = ref.watch(goBannerProvider(place.id!));
    // The whole room can see this screen, whoever is signed in on it.
    final parties = [
      for (final p in board.value?.parties ?? <PartyView>[])
        if (!p.womenOnly) p,
    ];
    // Everyone but this screen.
    final phones = (board.value?.watching ?? 1) - 1;
    final link = ref.watch(joinLinkProvider(place.id!)).value;

    // Where the room is heading, busiest first.
    final going = [
      if (place.group)
        for (final r
            in ref.watch(goingProvider(place.id!)).value ?? <AreaGoing>[])
          if (r.waiting > 0) r,
    ];

    final impact = place.group
        ? ref.watch(impactProvider(place.id!)).value
        : null;

    final Widget rows;
    if (!board.hasValue) {
      rows = _BoardNote(
        board.hasError ? "Can't reach Huddle. Reconnecting…" : 'Loading…',
        dark.titleLarge!,
      );
    } else if (parties.isEmpty) {
      rows = _BoardNote(
        impact != null && impact.rides > 0
            ? 'No parties open now. Scan to start one.'
            : 'No parties yet. Scan to start one.',
        dark.headlineMedium!,
      );
    } else {
      rows = ListView.separated(
        itemCount: parties.length,
        separatorBuilder: (_, _) =>
            const Divider(color: Color(0xFF3C6453), indent: 32, endIndent: 32),
        itemBuilder: (_, i) => BoardRow(
          key: ValueKey(parties[i].id),
          party: parties[i],
          big: true,
        ),
      );
    }

    return Scaffold(
      backgroundColor: HuddleColors.ink,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 28, 32, 16),
                    child: Row(
                      children: [
                        if (Navigator.of(context).canPop()) ...[
                          IconButton(
                            tooltip: 'Back',
                            color: Colors.white,
                            iconSize: 32,
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Text(
                            place.name,
                            style: dark.displaySmall!.copyWith(fontSize: 52),
                          ),
                        ),
                        if (MediaQuery.sizeOf(context).width >= 900) ...[
                          const SizedBox(width: 24),
                          const HuddleLogo(height: 56, onDark: true),
                        ],
                      ],
                    ),
                  ),
                  if (banner != null)
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: HuddleColors.lilac,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          banner,
                          style: text.headlineMedium,
                        ),
                      ),
                    ),
                  Expanded(child: rows),
                  if (impact != null && impact.rides > 0) _Impact(impact),
                ],
              ),
            ),
            Container(
              width: 340,
              color: HuddleColors.lilac,
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kIsWeb) ...[
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(12),
                      child: link == null
                          ? null
                          : QrImageView(
                              data: link,
                              padding: EdgeInsets.zero,
                              semanticsLabel: 'Code that opens this board',
                            ),
                    ),
                    const SizedBox(height: 20),
                    Text('Scan to join this board', style: text.headlineMedium),
                  ],
                  if (place.code case final code? when place.group)
                    Text(readableCode(code), style: text.headlineMedium),
                  if (going.isEmpty)
                    const Spacer()
                  else ...[
                    const SizedBox(height: 20),
                    Text("Who's going where", style: text.titleLarge),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final r in going) ...[
                            const SizedBox(height: 10),
                            Text(r.area.name, style: text.titleLarge),
                            Text(
                              '${r.waiting} waiting',
                              style: text.titleMedium,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (phones > 0)
                    Text(
                      phones == 1
                          ? '1 person on it now'
                          : '$phones people on it now',
                      style: text.headlineMedium,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What this room has done together so far.
class _Impact extends StatelessWidget {
  const _Impact(this.impact);

  final GroupImpact impact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: text.displaySmall!.copyWith(color: HuddleColors.lilac),
          ),
          Text(label, style: text.titleMedium!.copyWith(color: Colors.white)),
        ],
      ),
    );
    final fewer = impact.people - impact.rides;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Together so far',
            style: text.titleLarge!.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stat('${impact.people}', 'people shared a ride'),
              stat('$fewer', fewer == 1 ? 'fewer vehicle' : 'fewer vehicles'),
              stat(rupees(impact.saved), 'saved'),
              if (impact.answers > 0)
                stat(
                  '${impact.again} of ${impact.answers}',
                  'would use it again',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BoardNote extends StatelessWidget {
  const _BoardNote(this.message, this.style);

  final String message;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
    child: Text(message, style: style),
  );
}
