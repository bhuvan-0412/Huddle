import 'package:serverpod/serverpod.dart';

import '../../business/access.dart';
import '../../business/party_rules.dart';
import '../../business/views.dart';
import '../../generated/protocol.dart';

/// The page an emergency contact opens. It is about one member's own trip and
/// names nobody else. The link stops showing details a day after the ride.
class TripRoute extends WidgetRoute {
  @override
  Future<WebWidget?> build(Session session, Request request) async {
    final token = request.pathParameters.raw[#token];
    final member = token == null
        ? null
        : await PartyMember.db.findFirstRow(
            session,
            where: (t) => t.tripToken.equals(token) & t.status.inSet(seated),
            include: PartyMember.include(profile: Profile.include()),
          );
    if (member == null) return null;
    final party = (await Party.db.findById(
      session,
      member.partyId,
      include: Party.include(place: Place.include(), area: Area.include()),
    ))!;
    final age = DateTime.now().toUtc().difference(party.leavesAt);
    if (age > const Duration(days: 1)) return null;

    final reached = member.reachedAt;
    return _TripPage({
      'name': member.seatName(member.profile!),
      'from': party.place!.name,
      'to': dropName(party),
      'vehicle': [
        switch (party.vehicle) {
          VehicleType.auto => 'Auto',
          VehicleType.cab => 'Cab',
          VehicleType.suv => 'SUV',
        },
        if (party.ridePlate case final plate?) 'number ending $plate',
      ].join(', '),
      'status': reached != null
          ? 'Reached at ${_time(reached)}'
          : switch (party.status) {
              PartyStatus.open || PartyStatus.full =>
                'Waiting to leave at ${_time(party.leavesAt)}',
              PartyStatus.going => 'Meeting the group at the pickup point',
              PartyStatus.riding => 'On the way',
              PartyStatus.done => 'Ride ended, arrival not confirmed yet',
              PartyStatus.cancelled => 'Trip cancelled',
            },
      'class': reached != null ? 'safe' : 'moving',
      'live': reached == null,
    });
  }

  /// India has one time zone and no daylight saving.
  String _time(DateTime utc) {
    final t = utc.toUtc().add(const Duration(hours: 5, minutes: 30));
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${t.hour < 12 ? 'am' : 'pm'}';
  }
}

class _TripPage extends TemplateWidget {
  _TripPage(Map<String, dynamic> data) : super(name: 'trip') {
    values = data;
  }
}
