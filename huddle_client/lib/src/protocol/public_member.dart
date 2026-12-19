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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'member_status.dart' as _iolegqnm;

/// The only view of a person that other users ever receive.
abstract class PublicMember
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PublicMember._({
    required this.id,
    required this.shownName,
    this.bookedBy,
    required this.status,
    required this.etaAt,
    required this.isLeader,
    required this.isMe,
    required this.isPayer,
    required this.rides,
    required this.noShows,
    required this.unpaidRides,
    required this.unpaidHere,
    bool? practice,
    bool? emailVerified,
  }) : practice = practice ?? false,
       emailVerified = emailVerified ?? false;

  factory PublicMember({
    required int id,
    required String shownName,
    String? bookedBy,
    required _iolegqnm.MemberStatus status,
    required DateTime etaAt,
    required bool isLeader,
    required bool isMe,
    required bool isPayer,
    required int rides,
    required int noShows,
    required int unpaidRides,
    required bool unpaidHere,
    bool? practice,
    bool? emailVerified,
  }) = _PublicMemberImpl;

  factory PublicMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return PublicMember(
      id: jsonSerialization['id'] as int,
      shownName: jsonSerialization['shownName'] as String,
      bookedBy: jsonSerialization['bookedBy'] as String?,
      status: _iolegqnm.MemberStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      etaAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['etaAt']),
      isLeader: _isc.BoolJsonExtension.fromJson(jsonSerialization['isLeader']),
      isMe: _isc.BoolJsonExtension.fromJson(jsonSerialization['isMe']),
      isPayer: _isc.BoolJsonExtension.fromJson(jsonSerialization['isPayer']),
      rides: jsonSerialization['rides'] as int,
      noShows: jsonSerialization['noShows'] as int,
      unpaidRides: jsonSerialization['unpaidRides'] as int,
      unpaidHere: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['unpaidHere'],
      ),
      practice: jsonSerialization['practice'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['practice']),
      emailVerified: jsonSerialization['emailVerified'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['emailVerified']),
    );
  }

  int id;

  String shownName;

  /// Who booked the seat, when it is for someone else.
  String? bookedBy;

  _iolegqnm.MemberStatus status;

  DateTime etaAt;

  bool isLeader;

  bool isMe;

  /// Pays the driver, so the others owe them their share.
  bool isPayer;

  /// Rides this person completed.
  int rides;

  /// Rides this person missed after the party waited for them.
  int noShows;

  /// Rides a leader says they did not pay for.
  int unpaidRides;

  /// Whether the leader marked them unpaid in this party.
  bool unpaidHere;

  /// True for pretend practice riders.
  bool practice;

  /// True when this rider has verified a college or work email.
  bool emailVerified;

  /// Returns a shallow copy of this [PublicMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PublicMember copyWith({
    int? id,
    String? shownName,
    String? bookedBy,
    _iolegqnm.MemberStatus? status,
    DateTime? etaAt,
    bool? isLeader,
    bool? isMe,
    bool? isPayer,
    int? rides,
    int? noShows,
    int? unpaidRides,
    bool? unpaidHere,
    bool? practice,
    bool? emailVerified,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PublicMember',
      'id': id,
      'shownName': shownName,
      if (bookedBy != null) 'bookedBy': bookedBy,
      'status': status.toJson(),
      'etaAt': etaAt.toJson(),
      'isLeader': isLeader,
      'isMe': isMe,
      'isPayer': isPayer,
      'rides': rides,
      'noShows': noShows,
      'unpaidRides': unpaidRides,
      'unpaidHere': unpaidHere,
      'practice': practice,
      'emailVerified': emailVerified,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PublicMember',
      'id': id,
      'shownName': shownName,
      if (bookedBy != null) 'bookedBy': bookedBy,
      'status': status.toJson(),
      'etaAt': etaAt.toJson(),
      'isLeader': isLeader,
      'isMe': isMe,
      'isPayer': isPayer,
      'rides': rides,
      'noShows': noShows,
      'unpaidRides': unpaidRides,
      'unpaidHere': unpaidHere,
      'practice': practice,
      'emailVerified': emailVerified,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PublicMemberImpl extends PublicMember {
  _PublicMemberImpl({
    required int id,
    required String shownName,
    String? bookedBy,
    required _iolegqnm.MemberStatus status,
    required DateTime etaAt,
    required bool isLeader,
    required bool isMe,
    required bool isPayer,
    required int rides,
    required int noShows,
    required int unpaidRides,
    required bool unpaidHere,
    bool? practice,
    bool? emailVerified,
  }) : super._(
         id: id,
         shownName: shownName,
         bookedBy: bookedBy,
         status: status,
         etaAt: etaAt,
         isLeader: isLeader,
         isMe: isMe,
         isPayer: isPayer,
         rides: rides,
         noShows: noShows,
         unpaidRides: unpaidRides,
         unpaidHere: unpaidHere,
         practice: practice,
         emailVerified: emailVerified,
       );

  /// Returns a shallow copy of this [PublicMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PublicMember copyWith({
    int? id,
    String? shownName,
    Object? bookedBy = _Undefined,
    _iolegqnm.MemberStatus? status,
    DateTime? etaAt,
    bool? isLeader,
    bool? isMe,
    bool? isPayer,
    int? rides,
    int? noShows,
    int? unpaidRides,
    bool? unpaidHere,
    bool? practice,
    bool? emailVerified,
  }) {
    return PublicMember(
      id: id ?? this.id,
      shownName: shownName ?? this.shownName,
      bookedBy: bookedBy is String? ? bookedBy : this.bookedBy,
      status: status ?? this.status,
      etaAt: etaAt ?? this.etaAt,
      isLeader: isLeader ?? this.isLeader,
      isMe: isMe ?? this.isMe,
      isPayer: isPayer ?? this.isPayer,
      rides: rides ?? this.rides,
      noShows: noShows ?? this.noShows,
      unpaidRides: unpaidRides ?? this.unpaidRides,
      unpaidHere: unpaidHere ?? this.unpaidHere,
      practice: practice ?? this.practice,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }
}
