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

enum PartyEventType implements _isc.SerializableModel {
  connected,
  presence,
  created,
  joined,
  requested,
  approved,
  declined,
  left,
  leaderChanged,
  waitExtended,
  etaChanged,
  chat,
  go,
  here,
  find,
  noShow,
  riding,
  fare,
  reached,
  done,
  cancelled,
  paymentMarked,
  rideFound,
  profileUpdated,

  /// How many people in a group are going where has changed.
  waiting;

  static PartyEventType fromJson(String name) {
    switch (name) {
      case 'connected':
        return PartyEventType.connected;
      case 'presence':
        return PartyEventType.presence;
      case 'created':
        return PartyEventType.created;
      case 'joined':
        return PartyEventType.joined;
      case 'requested':
        return PartyEventType.requested;
      case 'approved':
        return PartyEventType.approved;
      case 'declined':
        return PartyEventType.declined;
      case 'left':
        return PartyEventType.left;
      case 'leaderChanged':
        return PartyEventType.leaderChanged;
      case 'waitExtended':
        return PartyEventType.waitExtended;
      case 'etaChanged':
        return PartyEventType.etaChanged;
      case 'chat':
        return PartyEventType.chat;
      case 'go':
        return PartyEventType.go;
      case 'here':
        return PartyEventType.here;
      case 'find':
        return PartyEventType.find;
      case 'noShow':
        return PartyEventType.noShow;
      case 'riding':
        return PartyEventType.riding;
      case 'fare':
        return PartyEventType.fare;
      case 'reached':
        return PartyEventType.reached;
      case 'done':
        return PartyEventType.done;
      case 'cancelled':
        return PartyEventType.cancelled;
      case 'paymentMarked':
        return PartyEventType.paymentMarked;
      case 'rideFound':
        return PartyEventType.rideFound;
      case 'profileUpdated':
        return PartyEventType.profileUpdated;
      case 'waiting':
        return PartyEventType.waiting;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "PartyEventType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
