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

/// How many people in a group are heading to one area. Counts only, no people.
abstract class AreaGoing
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AreaGoing._({
    required this.area,
    required this.waiting,
    required this.openSeats,
    required this.mine,
  });

  factory AreaGoing({
    required _i5gtkc5a.Area area,
    required int waiting,
    required int openSeats,
    required bool mine,
  }) = _AreaGoingImpl;

  factory AreaGoing.fromJson(Map<String, dynamic> jsonSerialization) {
    return AreaGoing(
      area: _ik53ze0v.Protocol().deserialize<_i5gtkc5a.Area>(
        jsonSerialization['area'],
      ),
      waiting: jsonSerialization['waiting'] as int,
      openSeats: jsonSerialization['openSeats'] as int,
      mine: _isc.BoolJsonExtension.fromJson(jsonSerialization['mine']),
    );
  }

  _i5gtkc5a.Area area;

  /// People still looking for a party, including the caller.
  int waiting;

  /// Free seats in parties to this area that the caller may see.
  int openSeats;

  /// Whether the caller is one of the people waiting.
  bool mine;

  /// Returns a shallow copy of this [AreaGoing]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AreaGoing copyWith({
    _i5gtkc5a.Area? area,
    int? waiting,
    int? openSeats,
    bool? mine,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AreaGoing',
      'area': area.toJson(),
      'waiting': waiting,
      'openSeats': openSeats,
      'mine': mine,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AreaGoing',
      'area': area.toJsonForProtocol(),
      'waiting': waiting,
      'openSeats': openSeats,
      'mine': mine,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AreaGoingImpl extends AreaGoing {
  _AreaGoingImpl({
    required _i5gtkc5a.Area area,
    required int waiting,
    required int openSeats,
    required bool mine,
  }) : super._(
         area: area,
         waiting: waiting,
         openSeats: openSeats,
         mine: mine,
       );

  /// Returns a shallow copy of this [AreaGoing]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AreaGoing copyWith({
    _i5gtkc5a.Area? area,
    int? waiting,
    int? openSeats,
    bool? mine,
  }) {
    return AreaGoing(
      area: area ?? this.area.copyWith(),
      waiting: waiting ?? this.waiting,
      openSeats: openSeats ?? this.openSeats,
      mine: mine ?? this.mine,
    );
  }
}
