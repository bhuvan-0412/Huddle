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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import 'app_language.dart' as _ih6qz9bo;
import 'gender.dart' as _i7sh9gcj;

/// A Huddle user. Server only: other users never receive this class.
abstract class Profile
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Profile._({
    this.id,
    required this.authUserId,
    required this.phone,
    String? displayName,
    required this.username,
    bool? showUsername,
    this.gender,
    this.language,
    String? emergencyContact,
    bool? practice,
    this.verifiedEmail,
    this.emailVerifiedAt,
    this.womenOnlyPausedAt,
    this.completedAt,
  }) : displayName = displayName ?? '',
       showUsername = showUsername ?? true,
       emergencyContact = emergencyContact ?? '',
       practice = practice ?? false;

  factory Profile({
    int? id,
    required _is.UuidValue authUserId,
    required String phone,
    String? displayName,
    required String username,
    bool? showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    String? emergencyContact,
    bool? practice,
    String? verifiedEmail,
    DateTime? emailVerifiedAt,
    DateTime? womenOnlyPausedAt,
    DateTime? completedAt,
  }) = _ProfileImpl;

  factory Profile.fromJson(Map<String, dynamic> jsonSerialization) {
    return Profile(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      phone: jsonSerialization['phone'] as String,
      displayName: jsonSerialization['displayName'] as String?,
      username: jsonSerialization['username'] as String,
      showUsername: jsonSerialization['showUsername'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['showUsername']),
      gender: jsonSerialization['gender'] == null
          ? null
          : _i7sh9gcj.Gender.fromJson((jsonSerialization['gender'] as String)),
      language: jsonSerialization['language'] == null
          ? null
          : _ih6qz9bo.AppLanguage.fromJson(
              (jsonSerialization['language'] as String),
            ),
      emergencyContact: jsonSerialization['emergencyContact'] as String?,
      practice: jsonSerialization['practice'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['practice']),
      verifiedEmail: jsonSerialization['verifiedEmail'] as String?,
      emailVerifiedAt: jsonSerialization['emailVerifiedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['emailVerifiedAt'],
            ),
      womenOnlyPausedAt: jsonSerialization['womenOnlyPausedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['womenOnlyPausedAt'],
            ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  static final t = ProfileTable();

  static const db = ProfileRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  /// Verified phone number in E.164 form. Never leaves the server except to its owner.
  String phone;

  String displayName;

  String username;

  bool showUsername;

  _i7sh9gcj.Gender? gender;

  _ih6qz9bo.AppLanguage? language;

  String emergencyContact;

  /// True for the built-in practice riders (Practice Asha / Practice Ravi).
  bool practice;

  /// Verified college or work email. Never leaves the server except to its owner.
  String? verifiedEmail;

  DateTime? emailVerifiedAt;

  /// Set when two riders say this person isn't a woman. Keeps them out of
  /// women-only parties until the Huddle team clears it.
  DateTime? womenOnlyPausedAt;

  /// Set once sign-up is finished.
  DateTime? completedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Profile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Profile copyWith({
    int? id,
    _is.UuidValue? authUserId,
    String? phone,
    String? displayName,
    String? username,
    bool? showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    String? emergencyContact,
    bool? practice,
    String? verifiedEmail,
    DateTime? emailVerifiedAt = const _is.$UndefinedDateTime(),
    DateTime? womenOnlyPausedAt = const _is.$UndefinedDateTime(),
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Profile',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'phone': phone,
      'displayName': displayName,
      'username': username,
      'showUsername': showUsername,
      if (gender != null) 'gender': gender?.toJson(),
      if (language != null) 'language': language?.toJson(),
      'emergencyContact': emergencyContact,
      'practice': practice,
      if (verifiedEmail != null) 'verifiedEmail': verifiedEmail,
      if (emailVerifiedAt != null) 'emailVerifiedAt': emailVerifiedAt?.toJson(),
      if (womenOnlyPausedAt != null)
        'womenOnlyPausedAt': womenOnlyPausedAt?.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ProfileInclude include() {
    return ProfileInclude._();
  }

  static ProfileIncludeList includeList({
    _is.WhereExpressionBuilder<ProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    ProfileInclude? include,
  }) {
    return ProfileIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProfileImpl extends Profile {
  _ProfileImpl({
    int? id,
    required _is.UuidValue authUserId,
    required String phone,
    String? displayName,
    required String username,
    bool? showUsername,
    _i7sh9gcj.Gender? gender,
    _ih6qz9bo.AppLanguage? language,
    String? emergencyContact,
    bool? practice,
    String? verifiedEmail,
    DateTime? emailVerifiedAt,
    DateTime? womenOnlyPausedAt,
    DateTime? completedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         phone: phone,
         displayName: displayName,
         username: username,
         showUsername: showUsername,
         gender: gender,
         language: language,
         emergencyContact: emergencyContact,
         practice: practice,
         verifiedEmail: verifiedEmail,
         emailVerifiedAt: emailVerifiedAt,
         womenOnlyPausedAt: womenOnlyPausedAt,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [Profile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Profile copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    String? phone,
    String? displayName,
    String? username,
    bool? showUsername,
    Object? gender = _Undefined,
    Object? language = _Undefined,
    String? emergencyContact,
    bool? practice,
    Object? verifiedEmail = _Undefined,
    DateTime? emailVerifiedAt = const _is.$UndefinedDateTime(),
    DateTime? womenOnlyPausedAt = const _is.$UndefinedDateTime(),
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  }) {
    return Profile(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      showUsername: showUsername ?? this.showUsername,
      gender: gender is _i7sh9gcj.Gender? ? gender : this.gender,
      language: language is _ih6qz9bo.AppLanguage? ? language : this.language,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      practice: practice ?? this.practice,
      verifiedEmail: verifiedEmail is String?
          ? verifiedEmail
          : this.verifiedEmail,
      emailVerifiedAt: emailVerifiedAt is _is.UndefinedSentinel
          ? this.emailVerifiedAt
          : emailVerifiedAt,
      womenOnlyPausedAt: womenOnlyPausedAt is _is.UndefinedSentinel
          ? this.womenOnlyPausedAt
          : womenOnlyPausedAt,
      completedAt: completedAt is _is.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}

class ProfileUpdateTable extends _is.UpdateTable<ProfileTable> {
  ProfileUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> phone(String value) => _is.ColumnValue(
    table.phone,
    value,
  );

  _is.ColumnValue<String, String> displayName(String value) => _is.ColumnValue(
    table.displayName,
    value,
  );

  _is.ColumnValue<String, String> username(String value) => _is.ColumnValue(
    table.username,
    value,
  );

  _is.ColumnValue<bool, bool> showUsername(bool value) => _is.ColumnValue(
    table.showUsername,
    value,
  );

  _is.ColumnValue<_i7sh9gcj.Gender, _i7sh9gcj.Gender> gender(
    _i7sh9gcj.Gender? value,
  ) => _is.ColumnValue(
    table.gender,
    value,
  );

  _is.ColumnValue<_ih6qz9bo.AppLanguage, _ih6qz9bo.AppLanguage> language(
    _ih6qz9bo.AppLanguage? value,
  ) => _is.ColumnValue(
    table.language,
    value,
  );

  _is.ColumnValue<String, String> emergencyContact(String value) =>
      _is.ColumnValue(
        table.emergencyContact,
        value,
      );

  _is.ColumnValue<bool, bool> practice(bool value) => _is.ColumnValue(
    table.practice,
    value,
  );

  _is.ColumnValue<String, String> verifiedEmail(String? value) =>
      _is.ColumnValue(
        table.verifiedEmail,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> emailVerifiedAt(DateTime? value) =>
      _is.ColumnValue(
        table.emailVerifiedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> womenOnlyPausedAt(DateTime? value) =>
      _is.ColumnValue(
        table.womenOnlyPausedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _is.ColumnValue(
        table.completedAt,
        value,
      );
}

class ProfileTable extends _is.Table<int?> {
  ProfileTable({super.tableRelation}) : super(tableName: 'profile') {
    updateTable = ProfileUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    phone = _is.ColumnString(
      'phone',
      this,
    );
    displayName = _is.ColumnString(
      'displayName',
      this,
      hasDefault: true,
    );
    username = _is.ColumnString(
      'username',
      this,
    );
    showUsername = _is.ColumnBool(
      'showUsername',
      this,
      hasDefault: true,
    );
    gender = _is.ColumnEnum(
      'gender',
      this,
      _is.EnumSerialization.byName,
    );
    language = _is.ColumnEnum(
      'language',
      this,
      _is.EnumSerialization.byName,
    );
    emergencyContact = _is.ColumnString(
      'emergencyContact',
      this,
      hasDefault: true,
    );
    practice = _is.ColumnBool(
      'practice',
      this,
      hasDefault: true,
    );
    verifiedEmail = _is.ColumnString(
      'verifiedEmail',
      this,
    );
    emailVerifiedAt = _is.ColumnDateTime(
      'emailVerifiedAt',
      this,
    );
    womenOnlyPausedAt = _is.ColumnDateTime(
      'womenOnlyPausedAt',
      this,
    );
    completedAt = _is.ColumnDateTime(
      'completedAt',
      this,
    );
  }

  late final ProfileUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  /// Verified phone number in E.164 form. Never leaves the server except to its owner.
  late final _is.ColumnString phone;

  late final _is.ColumnString displayName;

  late final _is.ColumnString username;

  late final _is.ColumnBool showUsername;

  late final _is.ColumnEnum<_i7sh9gcj.Gender> gender;

  late final _is.ColumnEnum<_ih6qz9bo.AppLanguage> language;

  late final _is.ColumnString emergencyContact;

  /// True for the built-in practice riders (Practice Asha / Practice Ravi).
  late final _is.ColumnBool practice;

  /// Verified college or work email. Never leaves the server except to its owner.
  late final _is.ColumnString verifiedEmail;

  late final _is.ColumnDateTime emailVerifiedAt;

  /// Set when two riders say this person isn't a woman. Keeps them out of
  /// women-only parties until the Huddle team clears it.
  late final _is.ColumnDateTime womenOnlyPausedAt;

  /// Set once sign-up is finished.
  late final _is.ColumnDateTime completedAt;

  @override
  List<_is.Column> get columns => [
    id,
    authUserId,
    phone,
    displayName,
    username,
    showUsername,
    gender,
    language,
    emergencyContact,
    practice,
    verifiedEmail,
    emailVerifiedAt,
    womenOnlyPausedAt,
    completedAt,
  ];
}

class ProfileInclude extends _is.IncludeObject {
  ProfileInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Profile.t;
}

class ProfileIncludeList extends _is.IncludeList {
  ProfileIncludeList._({
    _is.WhereExpressionBuilder<ProfileTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Profile.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Profile.t;
}

class ProfileRepository {
  const ProfileRepository._();

  /// Returns a list of [Profile]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Profile>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Profile>(
      where: where?.call(Profile.t),
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Profile]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Profile.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Profile>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Profile>(
      where: where?.call(Profile.t),
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Profile] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Profile?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProfileTable>? where,
    int? offset,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Profile>(
      where: where?.call(Profile.t),
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Profile] by its [id] or null if no such row exists.
  Future<Profile?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Profile>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Profile]s in the list and returns the inserted rows.
  ///
  /// The returned [Profile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> insert(
    _is.DatabaseSession session,
    List<Profile> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Profile>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Profile] and returns the inserted row.
  ///
  /// The returned [Profile] will have its `id` field set.
  Future<Profile> insertRow(
    _is.DatabaseSession session,
    Profile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Profile>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Profile]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Profile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> upsert(
    _is.DatabaseSession session,
    List<Profile> rows, {
    required _is.ColumnSelections<ProfileTable> conflictColumns,
    _is.ColumnSelections<ProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<ProfileTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Profile>(
      rows,
      conflictColumns: conflictColumns(Profile.t),
      updateColumns: updateColumns?.call(Profile.t),
      updateWhere: updateWhere?.call(Profile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Profile] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Profile] will have its `id` field set.
  Future<Profile?> upsertRow(
    _is.DatabaseSession session,
    Profile row, {
    required _is.ColumnSelections<ProfileTable> conflictColumns,
    _is.ColumnSelections<ProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<ProfileTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Profile>(
      row,
      conflictColumns: conflictColumns(Profile.t),
      updateColumns: updateColumns?.call(Profile.t),
      updateWhere: updateWhere?.call(Profile.t),
      transaction: transaction,
    );
  }

  /// Updates all [Profile]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> update(
    _is.DatabaseSession session,
    List<Profile> rows, {
    _is.ColumnSelections<ProfileTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Profile>(
      rows,
      columns: columns?.call(Profile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Profile]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Profile> updateRow(
    _is.DatabaseSession session,
    Profile row, {
    _is.ColumnSelections<ProfileTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Profile>(
      row,
      columns: columns?.call(Profile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Profile] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Profile?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ProfileUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Profile>(
      id,
      columnValues: columnValues(Profile.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Profile]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ProfileUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ProfileTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Profile>(
      columnValues: columnValues(Profile.t.updateTable),
      where: where(Profile.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Profile]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> delete(
    _is.DatabaseSession session,
    List<Profile> rows, {
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Profile>(
      rows,
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Profile].
  Future<Profile> deleteRow(
    _is.DatabaseSession session,
    Profile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Profile>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Profile>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProfileTable> where,
    _is.OrderByBuilder<ProfileTable>? orderBy,
    _is.OrderByListBuilder<ProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Profile>(
      where: where(Profile.t),
      orderBy: orderBy?.call(Profile.t),
      orderByList: orderByList?.call(Profile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProfileTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Profile>(
      where: where?.call(Profile.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Profile] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProfileTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Profile>(
      where: where(Profile.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
