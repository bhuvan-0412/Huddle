import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../client.dart';
import 'board.dart';
import 'places.dart';
import 'rider.dart';

/// Letters of a group's code from whatever someone typed or pasted: the code
/// with or without its dash, or the whole link.
String groupCodeFrom(String typed) {
  final inLink = RegExp(r'[?&]group=([^&#\s]+)').firstMatch(typed);
  return (inLink?.group(1) ?? typed)
      .replaceAll(RegExp('[^A-Za-z0-9]'), '')
      .toUpperCase();
}

/// A code in two halves, easier to read out: "ABCD-EFGH".
String readableCode(String code) =>
    code.length < 8 ? code : '${code.substring(0, 4)}-${code.substring(4)}';

/// Whether a group has passed its closing time.
bool hasEnded(Place place) =>
    place.group &&
    place.closesAt != null &&
    !place.closesAt!.isAfter(DateTime.now());

/// Opens a group by its code and starts from it.
Future<void> openGroup(WidgetRef ref, String typed) async {
  final group = await client.party.placeByCode(groupCodeFrom(typed));
  ref.read(pickupIdProvider.notifier).choose(group.id!);
  ref.invalidate(myGroupsProvider);
}

/// Open groups this person has been in, so a refresh never loses one.
final myGroupsProvider = FutureProvider.autoDispose<List<Place>>(
  (ref) => client.group.mine(),
);

/// A group as it is now. Its closing time moves whenever a party starts.
final groupPlaceProvider = FutureProvider.autoDispose.family<Place, int>((
  ref,
  placeId,
) {
  _reloadWithBoard(ref, placeId);
  return client.party.place(placeId);
});

/// Where the people in a group are going. Reloads with the group's board.
final goingProvider = FutureProvider.autoDispose.family<List<AreaGoing>, int>((
  ref,
  placeId,
) {
  _reloadWithBoard(ref, placeId);
  return client.group.going(placeId, riding: ref.watch(ridingProvider));
});

/// What the group's shared rides have saved so far.
final impactProvider = FutureProvider.autoDispose.family<GroupImpact, int>((
  ref,
  placeId,
) {
  _reloadWithBoard(ref, placeId);
  return client.group.impact(placeId);
});

/// Keeps the place's live channel open and reloads on every change to it.
void _reloadWithBoard(Ref ref, int placeId) {
  ref.listen(boardProvider(placeId), (_, _) {});
  ref.watch(boardTickProvider(placeId));
}
