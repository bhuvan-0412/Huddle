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

/// Someone the signed-in user has blocked.
abstract class BlockedPerson
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  BlockedPerson._({
    required this.id,
    required this.shownName,
  });

  factory BlockedPerson({
    required int id,
    required String shownName,
  }) = _BlockedPersonImpl;

  factory BlockedPerson.fromJson(Map<String, dynamic> jsonSerialization) {
    return BlockedPerson(
      id: jsonSerialization['id'] as int,
      shownName: jsonSerialization['shownName'] as String,
    );
  }

  int id;

  String shownName;

  /// Returns a shallow copy of this [BlockedPerson]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BlockedPerson copyWith({
    int? id,
    String? shownName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BlockedPerson',
      'id': id,
      'shownName': shownName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BlockedPerson',
      'id': id,
      'shownName': shownName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _BlockedPersonImpl extends BlockedPerson {
  _BlockedPersonImpl({
    required int id,
    required String shownName,
  }) : super._(
         id: id,
         shownName: shownName,
       );

  /// Returns a shallow copy of this [BlockedPerson]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BlockedPerson copyWith({
    int? id,
    String? shownName,
  }) {
    return BlockedPerson(
      id: id ?? this.id,
      shownName: shownName ?? this.shownName,
    );
  }
}
