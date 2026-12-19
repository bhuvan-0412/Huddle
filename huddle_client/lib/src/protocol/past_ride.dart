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

/// One finished ride in the caller's own history.
abstract class PastRide
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PastRide._({
    required this.partyId,
    required this.from,
    required this.to,
    required this.endedAt,
    required this.people,
    required this.share,
    this.riderName,
  });

  factory PastRide({
    required int partyId,
    required String from,
    required String to,
    required DateTime endedAt,
    required int people,
    required double share,
    String? riderName,
  }) = _PastRideImpl;

  factory PastRide.fromJson(Map<String, dynamic> jsonSerialization) {
    return PastRide(
      partyId: jsonSerialization['partyId'] as int,
      from: jsonSerialization['from'] as String,
      to: jsonSerialization['to'] as String,
      endedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['endedAt'],
      ),
      people: jsonSerialization['people'] as int,
      share: (jsonSerialization['share'] as num).toDouble(),
      riderName: jsonSerialization['riderName'] as String?,
    );
  }

  int partyId;

  String from;

  String to;

  DateTime endedAt;

  int people;

  /// The caller's own share, in rupees.
  double share;

  /// Set when the ride was booked for someone else.
  String? riderName;

  /// Returns a shallow copy of this [PastRide]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PastRide copyWith({
    int? partyId,
    String? from,
    String? to,
    DateTime? endedAt,
    int? people,
    double? share,
    String? riderName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PastRide',
      'partyId': partyId,
      'from': from,
      'to': to,
      'endedAt': endedAt.toJson(),
      'people': people,
      'share': share,
      if (riderName != null) 'riderName': riderName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PastRide',
      'partyId': partyId,
      'from': from,
      'to': to,
      'endedAt': endedAt.toJson(),
      'people': people,
      'share': share,
      if (riderName != null) 'riderName': riderName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PastRideImpl extends PastRide {
  _PastRideImpl({
    required int partyId,
    required String from,
    required String to,
    required DateTime endedAt,
    required int people,
    required double share,
    String? riderName,
  }) : super._(
         partyId: partyId,
         from: from,
         to: to,
         endedAt: endedAt,
         people: people,
         share: share,
         riderName: riderName,
       );

  /// Returns a shallow copy of this [PastRide]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PastRide copyWith({
    int? partyId,
    String? from,
    String? to,
    DateTime? endedAt,
    int? people,
    double? share,
    Object? riderName = _Undefined,
  }) {
    return PastRide(
      partyId: partyId ?? this.partyId,
      from: from ?? this.from,
      to: to ?? this.to,
      endedAt: endedAt ?? this.endedAt,
      people: people ?? this.people,
      share: share ?? this.share,
      riderName: riderName is String? ? riderName : this.riderName,
    );
  }
}
