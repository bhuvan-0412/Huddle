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
import 'dart:typed_data' as _idt;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'app_language.dart' as _ih6qz9bo;

/// Text in the listener's language, with speech when available.
abstract class VoiceClip
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VoiceClip._({
    required this.text,
    required this.language,
    this.heard,
    this.heardLanguage,
    this.audio,
  });

  factory VoiceClip({
    required String text,
    required _ih6qz9bo.AppLanguage language,
    String? heard,
    _ih6qz9bo.AppLanguage? heardLanguage,
    _idt.ByteData? audio,
  }) = _VoiceClipImpl;

  factory VoiceClip.fromJson(Map<String, dynamic> jsonSerialization) {
    return VoiceClip(
      text: jsonSerialization['text'] as String,
      language: _ih6qz9bo.AppLanguage.fromJson(
        (jsonSerialization['language'] as String),
      ),
      heard: jsonSerialization['heard'] as String?,
      heardLanguage: jsonSerialization['heardLanguage'] == null
          ? null
          : _ih6qz9bo.AppLanguage.fromJson(
              (jsonSerialization['heardLanguage'] as String),
            ),
      audio: jsonSerialization['audio'] == null
          ? null
          : _isc.ByteDataJsonExtension.fromJson(jsonSerialization['audio']),
    );
  }

  String text;

  _ih6qz9bo.AppLanguage language;

  /// What the speaker said, for translations.
  String? heard;

  _ih6qz9bo.AppLanguage? heardLanguage;

  /// WAV audio. Null means the phone should speak [text] itself.
  _idt.ByteData? audio;

  /// Returns a shallow copy of this [VoiceClip]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VoiceClip copyWith({
    String? text,
    _ih6qz9bo.AppLanguage? language,
    String? heard,
    _ih6qz9bo.AppLanguage? heardLanguage,
    _idt.ByteData? audio,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VoiceClip',
      'text': text,
      'language': language.toJson(),
      if (heard != null) 'heard': heard,
      if (heardLanguage != null) 'heardLanguage': heardLanguage?.toJson(),
      if (audio != null) 'audio': audio?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VoiceClip',
      'text': text,
      'language': language.toJson(),
      if (heard != null) 'heard': heard,
      if (heardLanguage != null) 'heardLanguage': heardLanguage?.toJson(),
      if (audio != null) 'audio': audio?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VoiceClipImpl extends VoiceClip {
  _VoiceClipImpl({
    required String text,
    required _ih6qz9bo.AppLanguage language,
    String? heard,
    _ih6qz9bo.AppLanguage? heardLanguage,
    _idt.ByteData? audio,
  }) : super._(
         text: text,
         language: language,
         heard: heard,
         heardLanguage: heardLanguage,
         audio: audio,
       );

  /// Returns a shallow copy of this [VoiceClip]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VoiceClip copyWith({
    String? text,
    _ih6qz9bo.AppLanguage? language,
    Object? heard = _Undefined,
    Object? heardLanguage = _Undefined,
    Object? audio = _Undefined,
  }) {
    return VoiceClip(
      text: text ?? this.text,
      language: language ?? this.language,
      heard: heard is String? ? heard : this.heard,
      heardLanguage: heardLanguage is _ih6qz9bo.AppLanguage?
          ? heardLanguage
          : this.heardLanguage,
      audio: audio is _idt.ByteData? ? audio : this.audio?.clone(),
    );
  }
}
