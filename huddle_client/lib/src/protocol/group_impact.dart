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

/// What a group has done so far, from its real shared rides. Never names.
abstract class GroupImpact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  GroupImpact._({
    required this.rides,
    required this.people,
    required this.saved,
    required this.answers,
    required this.again,
  });

  factory GroupImpact({
    required int rides,
    required int people,
    required int saved,
    required int answers,
    required int again,
  }) = _GroupImpactImpl;

  factory GroupImpact.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroupImpact(
      rides: jsonSerialization['rides'] as int,
      people: jsonSerialization['people'] as int,
      saved: jsonSerialization['saved'] as int,
      answers: jsonSerialization['answers'] as int,
      again: jsonSerialization['again'] as int,
    );
  }

  int rides;

  int people;

  /// Whole rupees saved against everyone paying their own full fare.
  int saved;

  /// How many people answered, and how many would use Huddle again.
  int answers;

  int again;

  /// Returns a shallow copy of this [GroupImpact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  GroupImpact copyWith({
    int? rides,
    int? people,
    int? saved,
    int? answers,
    int? again,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroupImpact',
      'rides': rides,
      'people': people,
      'saved': saved,
      'answers': answers,
      'again': again,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GroupImpact',
      'rides': rides,
      'people': people,
      'saved': saved,
      'answers': answers,
      'again': again,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _GroupImpactImpl extends GroupImpact {
  _GroupImpactImpl({
    required int rides,
    required int people,
    required int saved,
    required int answers,
    required int again,
  }) : super._(
         rides: rides,
         people: people,
         saved: saved,
         answers: answers,
         again: again,
       );

  /// Returns a shallow copy of this [GroupImpact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  GroupImpact copyWith({
    int? rides,
    int? people,
    int? saved,
    int? answers,
    int? again,
  }) {
    return GroupImpact(
      rides: rides ?? this.rides,
      people: people ?? this.people,
      saved: saved ?? this.saved,
      answers: answers ?? this.answers,
      again: again ?? this.again,
    );
  }
}
