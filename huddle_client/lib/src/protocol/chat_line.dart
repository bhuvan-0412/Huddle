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

/// One chat message, in the reader's language when a translation exists.
abstract class ChatLine
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChatLine._({
    required this.id,
    this.memberId,
    this.senderName,
    required this.isMine,
    required this.text,
    this.original,
    required this.createdAt,
  });

  factory ChatLine({
    required int id,
    int? memberId,
    String? senderName,
    required bool isMine,
    required String text,
    String? original,
    required DateTime createdAt,
  }) = _ChatLineImpl;

  factory ChatLine.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatLine(
      id: jsonSerialization['id'] as int,
      memberId: jsonSerialization['memberId'] as int?,
      senderName: jsonSerialization['senderName'] as String?,
      isMine: _isc.BoolJsonExtension.fromJson(jsonSerialization['isMine']),
      text: jsonSerialization['text'] as String,
      original: jsonSerialization['original'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int id;

  int? memberId;

  String? senderName;

  bool isMine;

  String text;

  /// The message as written, when [text] is a translation.
  String? original;

  DateTime createdAt;

  /// Returns a shallow copy of this [ChatLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChatLine copyWith({
    int? id,
    int? memberId,
    String? senderName,
    bool? isMine,
    String? text,
    String? original,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatLine',
      'id': id,
      if (memberId != null) 'memberId': memberId,
      if (senderName != null) 'senderName': senderName,
      'isMine': isMine,
      'text': text,
      if (original != null) 'original': original,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatLine',
      'id': id,
      if (memberId != null) 'memberId': memberId,
      if (senderName != null) 'senderName': senderName,
      'isMine': isMine,
      'text': text,
      if (original != null) 'original': original,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChatLineImpl extends ChatLine {
  _ChatLineImpl({
    required int id,
    int? memberId,
    String? senderName,
    required bool isMine,
    required String text,
    String? original,
    required DateTime createdAt,
  }) : super._(
         id: id,
         memberId: memberId,
         senderName: senderName,
         isMine: isMine,
         text: text,
         original: original,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChatLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChatLine copyWith({
    int? id,
    Object? memberId = _Undefined,
    Object? senderName = _Undefined,
    bool? isMine,
    String? text,
    Object? original = _Undefined,
    DateTime? createdAt,
  }) {
    return ChatLine(
      id: id ?? this.id,
      memberId: memberId is int? ? memberId : this.memberId,
      senderName: senderName is String? ? senderName : this.senderName,
      isMine: isMine ?? this.isMine,
      text: text ?? this.text,
      original: original is String? ? original : this.original,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
