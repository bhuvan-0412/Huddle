/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:huddle_client/src/protocol/protocol.dart' as _ik53ze0v;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'area.dart' as _i5gtkc5a;
import 'join_mode.dart' as _i1yb0qp8;
import 'party_status.dart' as _id7m5phg;
import 'place.dart' as _isaqapjx;
import 'vehicle.dart' as _imszitsy;

/// A party as shown on the board and in search results.
abstract class PartyView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PartyView._({
    required this.id,
    required this.place,
    required this.dropLabel,
    this.area,
    this.dropLat,
    this.dropLng,
    required this.vehicle,
    required this.seats,
    required this.seatsTaken,
    required this.joinMode,
    required this.womenOnly,
    required this.leavesAt,
    required this.status,
    bool? openAtMeet,
    bool? practice,
    required this.leaderName,
    bool? leaderEmailVerified,
    required this.quotedFare,
    this.dropDistanceM,
    this.dropBearing,
    this.pickupDistanceM,
  }) : openAtMeet = openAtMeet ?? false,
       practice = practice ?? false,
       leaderEmailVerified = leaderEmailVerified ?? false;

  factory PartyView({
    required int id,
    required _isaqapjx.Place place,
    required String dropLabel,
    _i5gtkc5a.Area? area,
    double? dropLat,
    double? dropLng,
    required _imszitsy.VehicleType vehicle,
    required int seats,
    required int seatsTaken,
    required _i1yb0qp8.JoinMode joinMode,
    required bool womenOnly,
    required DateTime leavesAt,
    required _id7m5phg.PartyStatus status,
    bool? openAtMeet,
    bool? practice,
    required String leaderName,
    bool? leaderEmailVerified,
    required int quotedFare,
    int? dropDistanceM,
    int? dropBearing,
    int? pickupDistanceM,
  }) = _PartyViewImpl;

  factory PartyView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PartyView(
      id: jsonSerialization['id'] as int,
      place: _ik53ze0v.Protocol().deserialize<_isaqapjx.Place>(
        jsonSerialization['place'],
      ),
      dropLabel: jsonSerialization['dropLabel'] as String,
      area: jsonSerialization['area'] == null
          ? null
          : _ik53ze0v.Protocol().deserialize<_i5gtkc5a.Area>(
              jsonSerialization['area'],
            ),
      dropLat: (jsonSerialization['dropLat'] as num?)?.toDouble(),
      dropLng: (jsonSerialization['dropLng'] as num?)?.toDouble(),
      vehicle: _imszitsy.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      seats: jsonSerialization['seats'] as int,
      seatsTaken: jsonSerialization['seatsTaken'] as int,
      joinMode: _i1yb0qp8.JoinMode.fromJson(
        (jsonSerialization['joinMode'] as String),
      ),
      womenOnly: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['womenOnly'],
      ),
      leavesAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['leavesAt'],
      ),
      status: _id7m5phg.PartyStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      openAtMeet: jsonSerialization['openAtMeet'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['openAtMeet']),
      practice: jsonSerialization['practice'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['practice']),
      leaderName: jsonSerialization['leaderName'] as String,
      leaderEmailVerified: jsonSerialization['leaderEmailVerified'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['leaderEmailVerified'],
            ),
      quotedFare: jsonSerialization['quotedFare'] as int,
      dropDistanceM: jsonSerialization['dropDistanceM'] as int?,
      dropBearing: jsonSerialization['dropBearing'] as int?,
      pickupDistanceM: jsonSerialization['pickupDistanceM'] as int?,
    );
  }

  int id;

  _isaqapjx.Place place;

  /// What to call the drop: a landmark, or only its area while it is hidden.
  String dropLabel;

  /// The landmark nearest the drop and the exact point, or null while hidden.
  _i5gtkc5a.Area? area;

  double? dropLat;

  double? dropLng;

  _imszitsy.VehicleType vehicle;

  int seats;

  int seatsTaken;

  _i1yb0qp8.JoinMode joinMode;

  bool womenOnly;

  DateTime leavesAt;

  _id7m5phg.PartyStatus status;

  bool openAtMeet;

  bool practice;

  String leaderName;

  bool leaderEmailVerified;

  /// Whole rupees, for the whole ride.
  int quotedFare;

  /// Distance from the searcher's destination to the drop, rounded to 10 m, or
  /// to 100 m while the drop is hidden. Only in search results.
  int? dropDistanceM;

  /// Which way the drop is from there, in degrees clockwise from north. As
  /// rough as the distance while the drop is hidden.
  int? dropBearing;

  /// Distance from the viewer's chosen pickup to this party's pickup, in metres.
  int? pickupDistanceM;

  /// Returns a shallow copy of this [PartyView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PartyView copyWith({
    int? id,
    _isaqapjx.Place? place,
    String? dropLabel,
    _i5gtkc5a.Area? area = const _UndefinedPartyView$area(),
    double? dropLat,
    double? dropLng,
    _imszitsy.VehicleType? vehicle,
    int? seats,
    int? seatsTaken,
    _i1yb0qp8.JoinMode? joinMode,
    bool? womenOnly,
    DateTime? leavesAt,
    _id7m5phg.PartyStatus? status,
    bool? openAtMeet,
    bool? practice,
    String? leaderName,
    bool? leaderEmailVerified,
    int? quotedFare,
    int? dropDistanceM,
    int? dropBearing,
    int? pickupDistanceM,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PartyView',
      'id': id,
      'place': place.toJson(),
      'dropLabel': dropLabel,
      if (area != null) 'area': area?.toJson(),
      if (dropLat != null) 'dropLat': dropLat,
      if (dropLng != null) 'dropLng': dropLng,
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'seatsTaken': seatsTaken,
      'joinMode': joinMode.toJson(),
      'womenOnly': womenOnly,
      'leavesAt': leavesAt.toJson(),
      'status': status.toJson(),
      'openAtMeet': openAtMeet,
      'practice': practice,
      'leaderName': leaderName,
      'leaderEmailVerified': leaderEmailVerified,
      'quotedFare': quotedFare,
      if (dropDistanceM != null) 'dropDistanceM': dropDistanceM,
      if (dropBearing != null) 'dropBearing': dropBearing,
      if (pickupDistanceM != null) 'pickupDistanceM': pickupDistanceM,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PartyView',
      'id': id,
      'place': place.toJsonForProtocol(),
      'dropLabel': dropLabel,
      if (area != null) 'area': area?.toJsonForProtocol(),
      if (dropLat != null) 'dropLat': dropLat,
      if (dropLng != null) 'dropLng': dropLng,
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'seatsTaken': seatsTaken,
      'joinMode': joinMode.toJson(),
      'womenOnly': womenOnly,
      'leavesAt': leavesAt.toJson(),
      'status': status.toJson(),
      'openAtMeet': openAtMeet,
      'practice': practice,
      'leaderName': leaderName,
      'leaderEmailVerified': leaderEmailVerified,
      'quotedFare': quotedFare,
      if (dropDistanceM != null) 'dropDistanceM': dropDistanceM,
      if (dropBearing != null) 'dropBearing': dropBearing,
      if (pickupDistanceM != null) 'pickupDistanceM': pickupDistanceM,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPartyView$area extends _isc.UndefinedSentinel
    implements _i5gtkc5a.Area {
  const _UndefinedPartyView$area();
}

class _PartyViewImpl extends PartyView {
  _PartyViewImpl({
    required int id,
    required _isaqapjx.Place place,
    required String dropLabel,
    _i5gtkc5a.Area? area,
    double? dropLat,
    double? dropLng,
    required _imszitsy.VehicleType vehicle,
    required int seats,
    required int seatsTaken,
    required _i1yb0qp8.JoinMode joinMode,
    required bool womenOnly,
    required DateTime leavesAt,
    required _id7m5phg.PartyStatus status,
    bool? openAtMeet,
    bool? practice,
    required String leaderName,
    bool? leaderEmailVerified,
    required int quotedFare,
    int? dropDistanceM,
    int? dropBearing,
    int? pickupDistanceM,
  }) : super._(
         id: id,
         place: place,
         dropLabel: dropLabel,
         area: area,
         dropLat: dropLat,
         dropLng: dropLng,
         vehicle: vehicle,
         seats: seats,
         seatsTaken: seatsTaken,
         joinMode: joinMode,
         womenOnly: womenOnly,
         leavesAt: leavesAt,
         status: status,
         openAtMeet: openAtMeet,
         practice: practice,
         leaderName: leaderName,
         leaderEmailVerified: leaderEmailVerified,
         quotedFare: quotedFare,
         dropDistanceM: dropDistanceM,
         dropBearing: dropBearing,
         pickupDistanceM: pickupDistanceM,
       );

  /// Returns a shallow copy of this [PartyView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PartyView copyWith({
    int? id,
    _isaqapjx.Place? place,
    String? dropLabel,
    _i5gtkc5a.Area? area = const _UndefinedPartyView$area(),
    Object? dropLat = _Undefined,
    Object? dropLng = _Undefined,
    _imszitsy.VehicleType? vehicle,
    int? seats,
    int? seatsTaken,
    _i1yb0qp8.JoinMode? joinMode,
    bool? womenOnly,
    DateTime? leavesAt,
    _id7m5phg.PartyStatus? status,
    bool? openAtMeet,
    bool? practice,
    String? leaderName,
    bool? leaderEmailVerified,
    int? quotedFare,
    Object? dropDistanceM = _Undefined,
    Object? dropBearing = _Undefined,
    Object? pickupDistanceM = _Undefined,
  }) {
    return PartyView(
      id: id ?? this.id,
      place: place ?? this.place.copyWith(),
      dropLabel: dropLabel ?? this.dropLabel,
      area: area is _isc.UndefinedSentinel ? this.area?.copyWith() : area,
      dropLat: dropLat is double? ? dropLat : this.dropLat,
      dropLng: dropLng is double? ? dropLng : this.dropLng,
      vehicle: vehicle ?? this.vehicle,
      seats: seats ?? this.seats,
      seatsTaken: seatsTaken ?? this.seatsTaken,
      joinMode: joinMode ?? this.joinMode,
      womenOnly: womenOnly ?? this.womenOnly,
      leavesAt: leavesAt ?? this.leavesAt,
      status: status ?? this.status,
      openAtMeet: openAtMeet ?? this.openAtMeet,
      practice: practice ?? this.practice,
      leaderName: leaderName ?? this.leaderName,
      leaderEmailVerified: leaderEmailVerified ?? this.leaderEmailVerified,
      quotedFare: quotedFare ?? this.quotedFare,
      dropDistanceM: dropDistanceM is int? ? dropDistanceM : this.dropDistanceM,
      dropBearing: dropBearing is int? ? dropBearing : this.dropBearing,
      pickupDistanceM: pickupDistanceM is int?
          ? pickupDistanceM
          : this.pickupDistanceM,
    );
  }
}
