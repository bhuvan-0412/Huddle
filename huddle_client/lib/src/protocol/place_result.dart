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

/// A place returned by the wider map search (Photon).
abstract class PlaceResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlaceResult._({
    required this.name,
    required this.area,
    required this.lat,
    required this.lng,
  });

  factory PlaceResult({
    required String name,
    required String area,
    required double lat,
    required double lng,
  }) = _PlaceResultImpl;

  factory PlaceResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlaceResult(
      name: jsonSerialization['name'] as String,
      area: jsonSerialization['area'] as String,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
    );
  }

  String name;

  String area;

  double lat;

  double lng;

  /// Returns a shallow copy of this [PlaceResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlaceResult copyWith({
    String? name,
    String? area,
    double? lat,
    double? lng,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlaceResult',
      'name': name,
      'area': area,
      'lat': lat,
      'lng': lng,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlaceResult',
      'name': name,
      'area': area,
      'lat': lat,
      'lng': lng,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PlaceResultImpl extends PlaceResult {
  _PlaceResultImpl({
    required String name,
    required String area,
    required double lat,
    required double lng,
  }) : super._(
         name: name,
         area: area,
         lat: lat,
         lng: lng,
       );

  /// Returns a shallow copy of this [PlaceResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlaceResult copyWith({
    String? name,
    String? area,
    double? lat,
    double? lng,
  }) {
    return PlaceResult(
      name: name ?? this.name,
      area: area ?? this.area,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}
