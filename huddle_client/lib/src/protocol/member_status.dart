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

enum MemberStatus implements _isc.SerializableModel {
  requested,
  joined,
  here,
  reached,
  left,
  declined,
  noShow;

  static MemberStatus fromJson(String name) {
    switch (name) {
      case 'requested':
        return MemberStatus.requested;
      case 'joined':
        return MemberStatus.joined;
      case 'here':
        return MemberStatus.here;
      case 'reached':
        return MemberStatus.reached;
      case 'left':
        return MemberStatus.left;
      case 'declined':
        return MemberStatus.declined;
      case 'noShow':
        return MemberStatus.noShow;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "MemberStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
