import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'groups.dart';

/// Landmarks that name drops and pickups. Coordinates are approximate, from
/// OpenStreetMap where it has the place. Rows that already exist are kept.
Future<void> seedPlaces(Session session) async {
  await _retireOldPickups(session);
  await backfillGroups(session);

  Area a(String locality, String name, double lat, double lng) =>
      Area(locality: locality, name: name, lat: lat, lng: lng);
  await Area.db.insert(session, [
    a('Kondapur', 'Kondapur', 17.4588, 78.3731),
    a('Kondapur', 'Kothaguda Junction', 17.4587, 78.3639),
    a('Kondapur', 'Botanical Garden', 17.4555, 78.3640),
    a('Madhapur', 'Madhapur', 17.4409, 78.3916),
    a('Madhapur', 'Cyber Towers', 17.4507, 78.3801),
    a('Madhapur', 'Durgam Cheruvu', 17.4429, 78.3876),
    a('Madhapur', 'Inorbit Mall', 17.4346, 78.3867),
    a('Gachibowli', 'Gachibowli', 17.4436, 78.3520),
    a('Gachibowli', 'IIIT Hyderabad', 17.4452, 78.3483),
    a('Gachibowli', 'Gachibowli Stadium', 17.4494, 78.3485),
    a('Gachibowli', 'University of Hyderabad', 17.4530, 78.3270),
    a('Jubilee Hills', 'Peddamma Temple', 17.4306, 78.4049),
    a('Jubilee Hills', 'Film Nagar', 17.4141, 78.4105),
    a('Jubilee Hills', 'Apollo Hospital', 17.4149, 78.4132),
    a('Banjara Hills', 'Banjara Hills', 17.4177, 78.4399),
    a('Banjara Hills', 'GVK One Mall', 17.4193, 78.4485),
    a('Banjara Hills', 'City Center Mall', 17.4152, 78.4490),
    a('Kukatpally', 'Kukatpally', 17.4931, 78.4054),
    a('Kukatpally', 'Nexus Mall', 17.4842, 78.3889),
    a('Kukatpally', 'Moosapet', 17.4685, 78.4207),
    a('Begumpet', 'Begumpet', 17.4462, 78.4630),
    a('Begumpet', 'Prakash Nagar', 17.4442, 78.4711),
    a('Ameerpet', 'Ameerpet', 17.4374, 78.4487),
    a('Yousufguda', 'Yousufguda', 17.4387, 78.4280),
    a('Borabanda', 'Borabanda', 17.4591, 78.4079),
    a('Sanath Nagar', 'Sanath Nagar', 17.4569, 78.4435),
    a('Manikonda', 'Manikonda', 17.4000, 78.3862),
    a('Tolichowki', 'Tolichowki', 17.4003, 78.4118),
    a('Hitec City', 'Hitec City', 17.4435, 78.3772),
    a('Financial District', 'Financial District', 17.4148, 78.3430),
    a('Kokapet', 'Kokapet', 17.3953, 78.3331),
    a('Miyapur', 'Miyapur', 17.4968, 78.3614),
    a('Chandanagar', 'Chandanagar', 17.4950, 78.3250),
    a('Kompally', 'Kompally', 17.5350, 78.4850),
    a('Secunderabad', 'Secunderabad Station', 17.4337, 78.5016),
    a('Tarnaka', 'Tarnaka', 17.4284, 78.5390),
    a('Uppal', 'Uppal', 17.4018, 78.5602),
    a('ECIL', 'ECIL', 17.4730, 78.5710),
    a('Nagole', 'Nagole', 17.3700, 78.5650),
    a('LB Nagar', 'LB Nagar', 17.3457, 78.5522),
    a('Dilsukhnagar', 'Dilsukhnagar', 17.3688, 78.5247),
    a('Koti', 'Koti', 17.3850, 78.4867),
    a('Charminar', 'Charminar', 17.3616, 78.4747),
    a('Mehdipatnam', 'Mehdipatnam', 17.3950, 78.4400),
    a('Attapur', 'Attapur', 17.3670, 78.4290),
    a('Shamshabad', 'Shamshabad Airport', 17.2403, 78.4294),
  ], ignoreConflicts: true);
}

/// Ends the name of a pickup that only past rides still use. No new ride is
/// matched to one.
const retiredMark = '(old ';

/// Huddle used to start with these three pickups. Unused ones are deleted.
/// Ones that past rides point at get an ordinary name instead.
Future<void> _retireOldPickups(Session session) async {
  final old = await Place.db.find(
    session,
    where: (t) => t.name.inSet({
      'Ameerpet Metro Exit A',
      'Ameerpet Metro Exit B',
      'Ameerpet Metro (demo)',
    }),
    orderBy: (t) => t.id,
  );
  for (final place in old) {
    final rides = await Party.db.count(
      session,
      where: (t) => t.placeId.equals(place.id!),
    );
    if (rides == 0) {
      await Place.db.deleteRow(session, place);
    } else {
      await Place.db.updateRow(
        session,
        place.copyWith(name: 'Near Ameerpet $retiredMark${place.id})'),
      );
    }
  }
}
