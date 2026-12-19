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

/// A public landmark used as a drop point, never anyone's address.
/// [locality] is the neighbourhood it is in.
abstract class Area
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Area._({
    this.id,
    required this.name,
    required this.locality,
    required this.lat,
    required this.lng,
  });

  factory Area({
    int? id,
    required String name,
    required String locality,
    required double lat,
    required double lng,
  }) = _AreaImpl;

  factory Area.fromJson(Map<String, dynamic> jsonSerialization) {
    return Area(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      locality: jsonSerialization['locality'] as String,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String locality;

  double lat;

  double lng;

  /// Returns a shallow copy of this [Area]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Area copyWith({
    int? id,
    String? name,
    String? locality,
    double? lat,
    double? lng,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Area',
      if (id != null) 'id': id,
      'name': name,
      'locality': locality,
      'lat': lat,
      'lng': lng,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Area',
      if (id != null) 'id': id,
      'name': name,
      'locality': locality,
      'lat': lat,
      'lng': lng,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AreaImpl extends Area {
  _AreaImpl({
    int? id,
    required String name,
    required String locality,
    required double lat,
    required double lng,
  }) : super._(
         id: id,
         name: name,
         locality: locality,
         lat: lat,
         lng: lng,
       );

  /// Returns a shallow copy of this [Area]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Area copyWith({
    Object? id = _Undefined,
    String? name,
    String? locality,
    double? lat,
    double? lng,
  }) {
    return Area(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      locality: locality ?? this.locality,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}
