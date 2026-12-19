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

/// A pickup point, e.g. Ameerpet Metro Exit A.
abstract class Place
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Place._({
    this.id,
    required this.name,
    required this.lat,
    required this.lng,
    bool? demo,
    bool? custom,
    bool? group,
  }) : demo = demo ?? false,
       custom = custom ?? false,
       group = group ?? false;

  factory Place({
    int? id,
    required String name,
    required double lat,
    required double lng,
    bool? demo,
    bool? custom,
    bool? group,
  }) = _PlaceImpl;

  factory Place.fromJson(Map<String, dynamic> jsonSerialization) {
    return Place(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
      demo: jsonSerialization['demo'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['demo']),
      custom: jsonSerialization['custom'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['custom']),
      group: jsonSerialization['group'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['group']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  double lat;

  double lng;

  /// The stand-in pickup point that demo mode uses.
  bool demo;

  /// Made by a rider, so it is left out of the list everyone sees.
  bool custom;

  /// Many people leaving one spot, such as a classroom. Opened with its code.
  bool group;

  /// Returns a shallow copy of this [Place]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Place copyWith({
    int? id,
    String? name,
    double? lat,
    double? lng,
    bool? demo,
    bool? custom,
    bool? group,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Place',
      if (id != null) 'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      'demo': demo,
      'custom': custom,
      'group': group,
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
      'demo': demo,
      'custom': custom,
      'group': group,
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
    bool? demo,
    bool? custom,
    bool? group,
  }) : super._(
         id: id,
         name: name,
         lat: lat,
         lng: lng,
         demo: demo,
         custom: custom,
         group: group,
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
    bool? demo,
    bool? custom,
    bool? group,
  }) {
    return Place(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      demo: demo ?? this.demo,
      custom: custom ?? this.custom,
      group: group ?? this.group,
    );
  }
}
