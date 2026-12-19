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
import 'party_event_type.dart' as _io7ul7gt;

/// Streamed to phones when something changes. Never stored.
abstract class PartyEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PartyEvent._({
    required this.type,
    required this.partyId,
    this.memberId,
    this.message,
  });

  factory PartyEvent({
    required _io7ul7gt.PartyEventType type,
    required int partyId,
    int? memberId,
    String? message,
  }) = _PartyEventImpl;

  factory PartyEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return PartyEvent(
      type: _io7ul7gt.PartyEventType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      partyId: jsonSerialization['partyId'] as int,
      memberId: jsonSerialization['memberId'] as int?,
      message: jsonSerialization['message'] as String?,
    );
  }

  _io7ul7gt.PartyEventType type;

  int partyId;

  /// The member the event is about.
  int? memberId;

  String? message;

  /// Returns a shallow copy of this [PartyEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PartyEvent copyWith({
    _io7ul7gt.PartyEventType? type,
    int? partyId,
    int? memberId,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PartyEvent',
      'type': type.toJson(),
      'partyId': partyId,
      if (memberId != null) 'memberId': memberId,
      if (message != null) 'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PartyEvent',
      'type': type.toJson(),
      'partyId': partyId,
      if (memberId != null) 'memberId': memberId,
      if (message != null) 'message': message,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PartyEventImpl extends PartyEvent {
  _PartyEventImpl({
    required _io7ul7gt.PartyEventType type,
    required int partyId,
    int? memberId,
    String? message,
  }) : super._(
         type: type,
         partyId: partyId,
         memberId: memberId,
         message: message,
       );

  /// Returns a shallow copy of this [PartyEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PartyEvent copyWith({
    _io7ul7gt.PartyEventType? type,
    int? partyId,
    Object? memberId = _Undefined,
    Object? message = _Undefined,
  }) {
    return PartyEvent(
      type: type ?? this.type,
      partyId: partyId ?? this.partyId,
      memberId: memberId is int? ? memberId : this.memberId,
      message: message is String? ? message : this.message,
    );
  }
}
