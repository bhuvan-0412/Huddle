import 'dart:math';

import '../generated/protocol.dart';

/// People a vehicle carries, including the leader.
int seatsFor(VehicleType vehicle) => switch (vehicle) {
  VehicleType.auto => 3,
  VehicleType.cab => 4,
  VehicleType.suv => 6,
};

/// Great-circle distance in metres.
double haversineM(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusM = 6371000.0;
  double rad(double degrees) => degrees * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return 2 * earthRadiusM * asin(sqrt(min(1, a)));
}

/// Women-only parties are visible to, and joinable by, women only.
bool isOpenTo({required bool womenOnly, required Gender? gender}) =>
    !womenOnly || gender == Gender.female;

/// Whether [me] may create, see, search, or join women-only parties.
/// Booking a seat for a woman does not grant access to a non-woman account.
bool mayUseWomenOnly(Profile me, {Gender? riding}) =>
    me.womenOnlyPausedAt == null &&
    isOpenTo(womenOnly: true, gender: me.gender) &&
    (riding == null || riding == Gender.female);

/// Whether [member] may lead a women-only party: an unpaused woman riding
/// herself (not a seat booked for someone else).
bool memberMayLeadWomenOnly(PartyMember member) =>
    member.riderName == null &&
    member.profile != null &&
    member.profile!.womenOnlyPausedAt == null &&
    member.profile!.gender == Gender.female;

/// Equal share in paise, rounded up so the payer is never short.
int equalSharePaise(int fare, int people) => (fare * 100 / people).ceil();

/// Equal share in rupees, rounded up to the paisa so the leader is never short.
double equalShare(int fare, int people) => equalSharePaise(fare, people) / 100;

/// The furthest drop anyone may search for, in metres.
const maxRadiusM = 5000;

/// How far from a known landmark a pickup or drop may be, in metres.
const coverageM = 10000;

/// People this close to each other share one pickup point, in metres.
const pickupWalkM = 500.0;

/// Normal pickups within this distance share one live board, in metres.
const boardNearbyM = 1000.0;

/// Bounding box around a point so SQL filters out distant places before exact
/// haversine distance is computed.
({double minLat, double maxLat, double minLng, double maxLng}) boundingBox(
  double lat,
  double lng,
  double radiusM,
) {
  const mPerDegLat = 111320.0;
  final dLat = radiusM / mPerDegLat;
  final cosLat = max(0.1, cos(lat * pi / 180));
  final dLng = radiusM / (mPerDegLat * cosLat);
  return (
    minLat: lat - dLat,
    maxLat: lat + dLat,
    minLng: lng - dLng,
    maxLng: lng + dLng,
  );
}

/// A sensible distance to travel alone from the drop, in metres. Shorter after
/// dark, because people walk the last bit by themselves.
int suggestedRadiusM(DateTime now) {
  // India has one time zone and no daylight saving.
  final hour = now.toUtc().add(const Duration(hours: 5, minutes: 30)).hour;
  return hour >= 21 || hour < 5 ? 500 : 1000;
}

/// The point strangers are measured against. A hidden drop is moved onto a
/// grid of about 100 m first: otherwise someone could search from several pins
/// and work out the exact spot from the distances.
({double lat, double lng}) publicDrop(Party party) {
  double snap(double degrees) => (degrees * 1000).round() / 1000;
  return party.showExactDrop
      ? (lat: party.dropLat, lng: party.dropLng)
      : (lat: snap(party.dropLat), lng: snap(party.dropLng));
}

/// The way from one point to another, in degrees clockwise from north.
double bearingDeg(double lat1, double lng1, double lat2, double lng2) {
  double rad(double degrees) => degrees * pi / 180;
  final dLng = rad(lng2 - lng1);
  final y = sin(dLng) * cos(rad(lat2));
  final x =
      cos(rad(lat1)) * sin(rad(lat2)) -
      sin(rad(lat1)) * cos(rad(lat2)) * cos(dLng);
  return (atan2(y, x) * 180 / pi + 360) % 360;
}

/// How far and which way a party's drop is from a destination, as a stranger
/// may know it. A hidden drop is given more roughly.
({int distanceM, int bearing}) publicWay(Party party, double lat, double lng) {
  final drop = publicDrop(party);
  final (metres, degrees) = party.showExactDrop ? (10, 5) : (100, 15);
  int round(double value, int to) => (value / to).round() * to;
  return (
    distanceM: round(haversineM(lat, lng, drop.lat, drop.lng), metres),
    bearing: round(bearingDeg(lat, lng, drop.lat, drop.lng), degrees) % 360,
  );
}

/// Metres from a destination to a party's drop, as a stranger may know it.
double publicDistanceM(Party party, double lat, double lng) {
  final drop = publicDrop(party);
  return haversineM(lat, lng, drop.lat, drop.lng);
}
