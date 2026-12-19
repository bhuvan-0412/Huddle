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
import 'party_view.dart' as _i7nzwjxs;
import 'public_member.dart' as _ir5lqezt;

/// Everything a member sees about their own party.
abstract class PartyDetail
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PartyDetail._({
    required this.party,
    required this.me,
    required this.members,
    required this.requests,
    this.colorIndex,
    this.flashPattern,
    this.ridePlate,
    required this.share,
  });

  factory PartyDetail({
    required _i7nzwjxs.PartyView party,
    required _ir5lqezt.PublicMember me,
    required List<_ir5lqezt.PublicMember> members,
    required List<_ir5lqezt.PublicMember> requests,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    required double share,
  }) = _PartyDetailImpl;

  factory PartyDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return PartyDetail(
      party: _ik53ze0v.Protocol().deserialize<_i7nzwjxs.PartyView>(
        jsonSerialization['party'],
      ),
      me: _ik53ze0v.Protocol().deserialize<_ir5lqezt.PublicMember>(
        jsonSerialization['me'],
      ),
      members: _ik53ze0v.Protocol().deserialize<List<_ir5lqezt.PublicMember>>(
        jsonSerialization['members'],
      ),
      requests: _ik53ze0v.Protocol().deserialize<List<_ir5lqezt.PublicMember>>(
        jsonSerialization['requests'],
      ),
      colorIndex: jsonSerialization['colorIndex'] as int?,
      flashPattern: jsonSerialization['flashPattern'] as String?,
      ridePlate: jsonSerialization['ridePlate'] as String?,
      share: (jsonSerialization['share'] as num).toDouble(),
    );
  }

  _i7nzwjxs.PartyView party;

  _ir5lqezt.PublicMember me;

  List<_ir5lqezt.PublicMember> members;

  /// Pending join requests. Only filled in for the leader.
  List<_ir5lqezt.PublicMember> requests;

  int? colorIndex;

  /// Short (.) and long (-) flashlight pattern shared by the party at Meet.
  String? flashPattern;

  /// The last four digits on the number plate, once someone has a ride.
  String? ridePlate;

  /// Each member's equal share of the quoted fare, in rupees.
  double share;

  /// Returns a shallow copy of this [PartyDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PartyDetail copyWith({
    _i7nzwjxs.PartyView? party,
    _ir5lqezt.PublicMember? me,
    List<_ir5lqezt.PublicMember>? members,
    List<_ir5lqezt.PublicMember>? requests,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    double? share,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PartyDetail',
      'party': party.toJson(),
      'me': me.toJson(),
      'members': members.toJson(valueToJson: (v) => v.toJson()),
      'requests': requests.toJson(valueToJson: (v) => v.toJson()),
      if (colorIndex != null) 'colorIndex': colorIndex,
      if (flashPattern != null) 'flashPattern': flashPattern,
      if (ridePlate != null) 'ridePlate': ridePlate,
      'share': share,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PartyDetail',
      'party': party.toJsonForProtocol(),
      'me': me.toJsonForProtocol(),
      'members': members.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'requests': requests.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (colorIndex != null) 'colorIndex': colorIndex,
      if (flashPattern != null) 'flashPattern': flashPattern,
      if (ridePlate != null) 'ridePlate': ridePlate,
      'share': share,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PartyDetailImpl extends PartyDetail {
  _PartyDetailImpl({
    required _i7nzwjxs.PartyView party,
    required _ir5lqezt.PublicMember me,
    required List<_ir5lqezt.PublicMember> members,
    required List<_ir5lqezt.PublicMember> requests,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    required double share,
  }) : super._(
         party: party,
         me: me,
         members: members,
         requests: requests,
         colorIndex: colorIndex,
         flashPattern: flashPattern,
         ridePlate: ridePlate,
         share: share,
       );

  /// Returns a shallow copy of this [PartyDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PartyDetail copyWith({
    _i7nzwjxs.PartyView? party,
    _ir5lqezt.PublicMember? me,
    List<_ir5lqezt.PublicMember>? members,
    List<_ir5lqezt.PublicMember>? requests,
    Object? colorIndex = _Undefined,
    Object? flashPattern = _Undefined,
    Object? ridePlate = _Undefined,
    double? share,
  }) {
    return PartyDetail(
      party: party ?? this.party.copyWith(),
      me: me ?? this.me.copyWith(),
      members: members ?? this.members.map((e0) => e0.copyWith()).toList(),
      requests: requests ?? this.requests.map((e0) => e0.copyWith()).toList(),
      colorIndex: colorIndex is int? ? colorIndex : this.colorIndex,
      flashPattern: flashPattern is String? ? flashPattern : this.flashPattern,
      ridePlate: ridePlate is String? ? ridePlate : this.ridePlate,
      share: share ?? this.share,
    );
  }
}
