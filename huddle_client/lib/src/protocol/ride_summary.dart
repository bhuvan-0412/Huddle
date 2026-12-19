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

/// The ride summary shown on every member's phone at the end.
abstract class RideSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RideSummary._({
    required this.people,
    required this.fare,
    required this.share,
    required this.savedEach,
    this.minutes,
    this.again,
  });

  factory RideSummary({
    required int people,
    required int fare,
    required double share,
    required double savedEach,
    int? minutes,
    bool? again,
  }) = _RideSummaryImpl;

  factory RideSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return RideSummary(
      people: jsonSerialization['people'] as int,
      fare: jsonSerialization['fare'] as int,
      share: (jsonSerialization['share'] as num).toDouble(),
      savedEach: (jsonSerialization['savedEach'] as num).toDouble(),
      minutes: jsonSerialization['minutes'] as int?,
      again: jsonSerialization['again'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['again']),
    );
  }

  int people;

  int fare;

  double share;

  /// What each person saved against paying the whole fare alone.
  double savedEach;

  int? minutes;

  /// The caller's own answer to "Would you use Huddle again?", if given.
  bool? again;

  /// Returns a shallow copy of this [RideSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RideSummary copyWith({
    int? people,
    int? fare,
    double? share,
    double? savedEach,
    int? minutes,
    bool? again,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RideSummary',
      'people': people,
      'fare': fare,
      'share': share,
      'savedEach': savedEach,
      if (minutes != null) 'minutes': minutes,
      if (again != null) 'again': again,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RideSummary',
      'people': people,
      'fare': fare,
      'share': share,
      'savedEach': savedEach,
      if (minutes != null) 'minutes': minutes,
      if (again != null) 'again': again,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideSummaryImpl extends RideSummary {
  _RideSummaryImpl({
    required int people,
    required int fare,
    required double share,
    required double savedEach,
    int? minutes,
    bool? again,
  }) : super._(
         people: people,
         fare: fare,
         share: share,
         savedEach: savedEach,
         minutes: minutes,
         again: again,
       );

  /// Returns a shallow copy of this [RideSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RideSummary copyWith({
    int? people,
    int? fare,
    double? share,
    double? savedEach,
    Object? minutes = _Undefined,
    Object? again = _Undefined,
  }) {
    return RideSummary(
      people: people ?? this.people,
      fare: fare ?? this.fare,
      share: share ?? this.share,
      savedEach: savedEach ?? this.savedEach,
      minutes: minutes is int? ? minutes : this.minutes,
      again: again is bool? ? again : this.again,
    );
  }
}
