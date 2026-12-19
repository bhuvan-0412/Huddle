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
import 'gender.dart' as _i7sh9gcj;

/// Who sits in the seat when someone books for a friend or family member.
abstract class Rider
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Rider._({
    required this.name,
    required this.gender,
  });

  factory Rider({
    required String name,
    required _i7sh9gcj.Gender gender,
  }) = _RiderImpl;

  factory Rider.fromJson(Map<String, dynamic> jsonSerialization) {
    return Rider(
      name: jsonSerialization['name'] as String,
      gender: _i7sh9gcj.Gender.fromJson(
        (jsonSerialization['gender'] as String),
      ),
    );
  }

  String name;

  _i7sh9gcj.Gender gender;

  /// Returns a shallow copy of this [Rider]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Rider copyWith({
    String? name,
    _i7sh9gcj.Gender? gender,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Rider',
      'name': name,
      'gender': gender.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Rider',
      'name': name,
      'gender': gender.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RiderImpl extends Rider {
  _RiderImpl({
    required String name,
    required _i7sh9gcj.Gender gender,
  }) : super._(
         name: name,
         gender: gender,
       );

  /// Returns a shallow copy of this [Rider]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Rider copyWith({
    String? name,
    _i7sh9gcj.Gender? gender,
  }) {
    return Rider(
      name: name ?? this.name,
      gender: gender ?? this.gender,
    );
  }
}
