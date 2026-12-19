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
import 'package:serverpod/serverpod.dart' as _is;

abstract class PracticeFutureCallAdvanceModel
    implements _is.SerializableModel, _is.ProtocolSerialization {
  PracticeFutureCallAdvanceModel._({
    required this.partyId,
    required this.step,
  });

  factory PracticeFutureCallAdvanceModel({
    required int partyId,
    required String step,
  }) = _PracticeFutureCallAdvanceModelImpl;

  factory PracticeFutureCallAdvanceModel.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PracticeFutureCallAdvanceModel(
      partyId: jsonSerialization['partyId'] as int,
      step: jsonSerialization['step'] as String,
    );
  }

  int partyId;

  String step;

  /// Returns a shallow copy of this [PracticeFutureCallAdvanceModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PracticeFutureCallAdvanceModel copyWith({
    int? partyId,
    String? step,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PracticeFutureCallAdvanceModel',
      'partyId': partyId,
      'step': step,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _PracticeFutureCallAdvanceModelImpl
    extends PracticeFutureCallAdvanceModel {
  _PracticeFutureCallAdvanceModelImpl({
    required int partyId,
    required String step,
  }) : super._(
         partyId: partyId,
         step: step,
       );

  /// Returns a shallow copy of this [PracticeFutureCallAdvanceModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PracticeFutureCallAdvanceModel copyWith({
    int? partyId,
    String? step,
  }) {
    return PracticeFutureCallAdvanceModel(
      partyId: partyId ?? this.partyId,
      step: step ?? this.step,
    );
  }
}
