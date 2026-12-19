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

/// A pickup point. Made the first time someone leaves from there.
abstract class Place
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Place._({
    this.id,
    required this.name,
    required this.lat,
    required this.lng,
    bool? group,
    this.code,
    this.closesAt,
    this.createdAt,
  }) : group = group ?? false;

  factory Place({
    int? id,
    required String name,
    required double lat,
    required double lng,
    bool? group,
    String? code,
    DateTime? closesAt,
    DateTime? createdAt,
  }) = _PlaceImpl;

  factory Place.fromJson(Map<String, dynamic> jsonSerialization) {
    return Place(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
      group: jsonSerialization['group'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['group']),
      code: jsonSerialization['code'] as String?,
      closesAt: jsonSerialization['closesAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['closesAt']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  double lat;

  double lng;

  /// Many people leaving one spot, such as a classroom. Opened with its code.
  bool group;

  /// Unique random code for groups (at least 8 easy-to-read chars).
  String? code;

  /// When a group closes (6 h after creation or last party, whichever is later).
  DateTime? closesAt;

  DateTime? createdAt;

  /// Returns a shallow copy of this [Place]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Place copyWith({
    int? id,
    String? name,
    double? lat,
    double? lng,
    bool? group,
    String? code,
    DateTime? closesAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Place',
      if (id != null) 'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      'group': group,
      if (code != null) 'code': code,
      if (closesAt != null) 'closesAt': closesAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Place',
      if (id != null) 'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      'group': group,
      if (code != null) 'code': code,
      if (closesAt != null) 'closesAt': closesAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlaceImpl extends Place {
  _PlaceImpl({
    int? id,
    required String name,
    required double lat,
    required double lng,
    bool? group,
    String? code,
    DateTime? closesAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         lat: lat,
         lng: lng,
         group: group,
         code: code,
         closesAt: closesAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Place]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Place copyWith({
    Object? id = _Undefined,
    String? name,
    double? lat,
    double? lng,
    bool? group,
    Object? code = _Undefined,
    DateTime? closesAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt = const _isc.$UndefinedDateTime(),
  }) {
    return Place(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      group: group ?? this.group,
      code: code is String? ? code : this.code,
      closesAt: closesAt is _isc.UndefinedSentinel ? this.closesAt : closesAt,
      createdAt: createdAt is _isc.UndefinedSentinel
          ? this.createdAt
          : createdAt,
    );
  }
}
