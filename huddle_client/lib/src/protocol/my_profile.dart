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
import 'app_language.dart' as _ih6qz9bo;
import 'gender.dart' as _i7sh9gcj;

/// The signed-in user's own profile. Only ever returned to its owner.
abstract class MyProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MyProfile._({
    required this.phone,
    required this.displayName,
    required this.username,
    required this.showUsername,
    this.gender,
    this.language,
    required this.emergencyContact,
    this.verifiedEmail,
    this.emailVerifiedAt,
    required this.womenOnlyPaused,
    required this.complete,
  });

  factory MyProfile({
    required String phone,
    required String displayName,
    required String username,
    required bool showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    required String emergencyContact,
    String? verifiedEmail,
    DateTime? emailVerifiedAt,
    required bool womenOnlyPaused,
    required bool complete,
  }) = _MyProfileImpl;

  factory MyProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return MyProfile(
      phone: jsonSerialization['phone'] as String,
      displayName: jsonSerialization['displayName'] as String,
      username: jsonSerialization['username'] as String,
      showUsername: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['showUsername'],
      ),
      gender: jsonSerialization['gender'] == null
          ? null
          : _i7sh9gcj.Gender.fromJson((jsonSerialization['gender'] as String)),
      language: jsonSerialization['language'] == null
          ? null
          : _ih6qz9bo.AppLanguage.fromJson(
              (jsonSerialization['language'] as String),
            ),
      emergencyContact: jsonSerialization['emergencyContact'] as String,
      verifiedEmail: jsonSerialization['verifiedEmail'] as String?,
      emailVerifiedAt: jsonSerialization['emailVerifiedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['emailVerifiedAt'],
            ),
      womenOnlyPaused: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['womenOnlyPaused'],
      ),
      complete: _isc.BoolJsonExtension.fromJson(jsonSerialization['complete']),
    );
  }

  String phone;

  String displayName;

  String username;

  bool showUsername;

  _i7sh9gcj.Gender? gender;

  _ih6qz9bo.AppLanguage? language;

  String emergencyContact;

  String? verifiedEmail;

  DateTime? emailVerifiedAt;

  bool womenOnlyPaused;

  bool complete;

  /// Returns a shallow copy of this [MyProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MyProfile copyWith({
    String? phone,
    String? displayName,
    String? username,
    bool? showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    String? emergencyContact,
    String? verifiedEmail,
    DateTime? emailVerifiedAt = const _isc.$UndefinedDateTime(),
    bool? womenOnlyPaused,
    bool? complete,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MyProfile',
      'phone': phone,
      'displayName': displayName,
      'username': username,
      'showUsername': showUsername,
      if (gender != null) 'gender': gender?.toJson(),
      if (language != null) 'language': language?.toJson(),
      'emergencyContact': emergencyContact,
      if (verifiedEmail != null) 'verifiedEmail': verifiedEmail,
      if (emailVerifiedAt != null) 'emailVerifiedAt': emailVerifiedAt?.toJson(),
      'womenOnlyPaused': womenOnlyPaused,
      'complete': complete,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MyProfile',
      'phone': phone,
      'displayName': displayName,
      'username': username,
      'showUsername': showUsername,
      if (gender != null) 'gender': gender?.toJson(),
      if (language != null) 'language': language?.toJson(),
      'emergencyContact': emergencyContact,
      if (verifiedEmail != null) 'verifiedEmail': verifiedEmail,
      if (emailVerifiedAt != null) 'emailVerifiedAt': emailVerifiedAt?.toJson(),
      'womenOnlyPaused': womenOnlyPaused,
      'complete': complete,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MyProfileImpl extends MyProfile {
  _MyProfileImpl({
    required String phone,
    required String displayName,
    required String username,
    required bool showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    required String emergencyContact,
    String? verifiedEmail,
    DateTime? emailVerifiedAt,
    required bool womenOnlyPaused,
    required bool complete,
  }) : super._(
         phone: phone,
         displayName: displayName,
         username: username,
         showUsername: showUsername,
         gender: gender,
         language: language,
         emergencyContact: emergencyContact,
         verifiedEmail: verifiedEmail,
         emailVerifiedAt: emailVerifiedAt,
         womenOnlyPaused: womenOnlyPaused,
         complete: complete,
       );

  /// Returns a shallow copy of this [MyProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MyProfile copyWith({
    String? phone,
    String? displayName,
    String? username,
    bool? showUsername,
    Object? gender = _Undefined,
    Object? language = _Undefined,
    String? emergencyContact,
    Object? verifiedEmail = _Undefined,
    DateTime? emailVerifiedAt = const _isc.$UndefinedDateTime(),
    bool? womenOnlyPaused,
    bool? complete,
  }) {
    return MyProfile(
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      showUsername: showUsername ?? this.showUsername,
      gender: gender is _i7sh9gcj.Gender? ? gender : this.gender,
      language: language is _ih6qz9bo.AppLanguage? ? language : this.language,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      verifiedEmail: verifiedEmail is String?
          ? verifiedEmail
          : this.verifiedEmail,
      emailVerifiedAt: emailVerifiedAt is _isc.UndefinedSentinel
          ? this.emailVerifiedAt
          : emailVerifiedAt,
      womenOnlyPaused: womenOnlyPaused ?? this.womenOnlyPaused,
      complete: complete ?? this.complete,
    );
  }
}
