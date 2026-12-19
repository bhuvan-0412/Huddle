/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:huddle_server/src/generated/protocol.dart' as _i8h64kwd;
import 'package:serverpod/serverpod.dart' as _is;
import 'gender.dart' as _i7sh9gcj;
import 'member_status.dart' as _iolegqnm;
import 'profile.dart' as _ilz0o8l0;

abstract class PartyMember
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PartyMember._({
    this.id,
    required this.partyId,
    required this.profileId,
    this.profile,
    this.riderName,
    this.riderGender,
    required this.status,
    required this.etaAt,
    DateTime? joinedAt,
    this.reachedAt,
    bool? unpaid,
    this.dismissedAt,
    this.agreedShare,
    required this.tripToken,
  }) : joinedAt = joinedAt ?? DateTime.now(),
       unpaid = unpaid ?? false;

  factory PartyMember({
    int? id,
    required int partyId,
    required int profileId,
    _ilz0o8l0.Profile? profile,
    String? riderName,
    _i7sh9gcj.Gender? riderGender,
    required _iolegqnm.MemberStatus status,
    required DateTime etaAt,
    DateTime? joinedAt,
    DateTime? reachedAt,
    bool? unpaid,
    DateTime? dismissedAt,
    int? agreedShare,
    required String tripToken,
  }) = _PartyMemberImpl;

  factory PartyMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return PartyMember(
      id: jsonSerialization['id'] as int?,
      partyId: jsonSerialization['partyId'] as int,
      profileId: jsonSerialization['profileId'] as int,
      profile: jsonSerialization['profile'] == null
          ? null
          : _i8h64kwd.Protocol().deserialize<_ilz0o8l0.Profile>(
              jsonSerialization['profile'],
            ),
      riderName: jsonSerialization['riderName'] as String?,
      riderGender: jsonSerialization['riderGender'] == null
          ? null
          : _i7sh9gcj.Gender.fromJson(
              (jsonSerialization['riderGender'] as String),
            ),
      status: _iolegqnm.MemberStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      etaAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['etaAt']),
      joinedAt: jsonSerialization['joinedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['joinedAt']),
      reachedAt: jsonSerialization['reachedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['reachedAt']),
      unpaid: jsonSerialization['unpaid'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['unpaid']),
      dismissedAt: jsonSerialization['dismissedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['dismissedAt'],
            ),
      agreedShare: jsonSerialization['agreedShare'] as int?,
      tripToken: jsonSerialization['tripToken'] as String,
    );
  }

  static final t = PartyMemberTable();

  static const db = PartyMemberRepository._();

  @override
  int? id;

  int partyId;

  int profileId;

  _ilz0o8l0.Profile? profile;

  /// Who sits in the seat, when the member booked it for someone else.
  String? riderName;

  _i7sh9gcj.Gender? riderGender;

  _iolegqnm.MemberStatus status;

  DateTime etaAt;

  DateTime joinedAt;

  DateTime? reachedAt;

  /// The leader said this member did not pay their share.
  bool unpaid;

  /// Set when the member closes the ride summary.
  DateTime? dismissedAt;

  /// The share in paise this member last agreed to when checking in.
  int? agreedShare;

  /// Unguessable key for the trip page sent to the emergency contact.
  String tripToken;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PartyMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PartyMember copyWith({
    int? id,
    int? partyId,
    int? profileId,
    _ilz0o8l0.Profile? profile = const _UndefinedPartyMember$profile(),
    String? riderName,
    _i7sh9gcj.Gender? riderGender,
    _iolegqnm.MemberStatus? status,
    DateTime? etaAt,
    DateTime? joinedAt,
    DateTime? reachedAt = const _is.$UndefinedDateTime(),
    bool? unpaid,
    DateTime? dismissedAt = const _is.$UndefinedDateTime(),
    int? agreedShare,
    String? tripToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PartyMember',
      if (id != null) 'id': id,
      'partyId': partyId,
      'profileId': profileId,
      if (profile != null) 'profile': profile?.toJson(),
      if (riderName != null) 'riderName': riderName,
      if (riderGender != null) 'riderGender': riderGender?.toJson(),
      'status': status.toJson(),
      'etaAt': etaAt.toJson(),
      'joinedAt': joinedAt.toJson(),
      if (reachedAt != null) 'reachedAt': reachedAt?.toJson(),
      'unpaid': unpaid,
      if (dismissedAt != null) 'dismissedAt': dismissedAt?.toJson(),
      if (agreedShare != null) 'agreedShare': agreedShare,
      'tripToken': tripToken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PartyMemberInclude include({_ilz0o8l0.ProfileInclude? profile}) {
    return PartyMemberInclude._(profile: profile);
  }

  static PartyMemberIncludeList includeList({
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    PartyMemberInclude? include,
  }) {
    return PartyMemberIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPartyMember$profile extends _is.UndefinedSentinel
    implements _ilz0o8l0.Profile {
  const _UndefinedPartyMember$profile();
}

class _PartyMemberImpl extends PartyMember {
  _PartyMemberImpl({
    int? id,
    required int partyId,
    required int profileId,
    _ilz0o8l0.Profile? profile,
    String? riderName,
    _i7sh9gcj.Gender? riderGender,
    required _iolegqnm.MemberStatus status,
    required DateTime etaAt,
    DateTime? joinedAt,
    DateTime? reachedAt,
    bool? unpaid,
    DateTime? dismissedAt,
    int? agreedShare,
    required String tripToken,
  }) : super._(
         id: id,
         partyId: partyId,
         profileId: profileId,
         profile: profile,
         riderName: riderName,
         riderGender: riderGender,
         status: status,
         etaAt: etaAt,
         joinedAt: joinedAt,
         reachedAt: reachedAt,
         unpaid: unpaid,
         dismissedAt: dismissedAt,
         agreedShare: agreedShare,
         tripToken: tripToken,
       );

  /// Returns a shallow copy of this [PartyMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PartyMember copyWith({
    Object? id = _Undefined,
    int? partyId,
    int? profileId,
    _ilz0o8l0.Profile? profile = const _UndefinedPartyMember$profile(),
    Object? riderName = _Undefined,
    Object? riderGender = _Undefined,
    _iolegqnm.MemberStatus? status,
    DateTime? etaAt,
    DateTime? joinedAt,
    DateTime? reachedAt = const _is.$UndefinedDateTime(),
    bool? unpaid,
    DateTime? dismissedAt = const _is.$UndefinedDateTime(),
    Object? agreedShare = _Undefined,
    String? tripToken,
  }) {
    return PartyMember(
      id: id is int? ? id : this.id,
      partyId: partyId ?? this.partyId,
      profileId: profileId ?? this.profileId,
      profile: profile is _is.UndefinedSentinel
          ? this.profile?.copyWith()
          : profile,
      riderName: riderName is String? ? riderName : this.riderName,
      riderGender: riderGender is _i7sh9gcj.Gender?
          ? riderGender
          : this.riderGender,
      status: status ?? this.status,
      etaAt: etaAt ?? this.etaAt,
      joinedAt: joinedAt ?? this.joinedAt,
      reachedAt: reachedAt is _is.UndefinedSentinel
          ? this.reachedAt
          : reachedAt,
      unpaid: unpaid ?? this.unpaid,
      dismissedAt: dismissedAt is _is.UndefinedSentinel
          ? this.dismissedAt
          : dismissedAt,
      agreedShare: agreedShare is int? ? agreedShare : this.agreedShare,
      tripToken: tripToken ?? this.tripToken,
    );
  }
}

class PartyMemberUpdateTable extends _is.UpdateTable<PartyMemberTable> {
  PartyMemberUpdateTable(super.table);

  _is.ColumnValue<int, int> partyId(int value) => _is.ColumnValue(
    table.partyId,
    value,
  );

  _is.ColumnValue<int, int> profileId(int value) => _is.ColumnValue(
    table.profileId,
    value,
  );

  _is.ColumnValue<String, String> riderName(String? value) => _is.ColumnValue(
    table.riderName,
    value,
  );

  _is.ColumnValue<_i7sh9gcj.Gender, _i7sh9gcj.Gender> riderGender(
    _i7sh9gcj.Gender? value,
  ) => _is.ColumnValue(
    table.riderGender,
    value,
  );

  _is.ColumnValue<_iolegqnm.MemberStatus, _iolegqnm.MemberStatus> status(
    _iolegqnm.MemberStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> etaAt(DateTime value) => _is.ColumnValue(
    table.etaAt,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> joinedAt(DateTime value) =>
      _is.ColumnValue(
        table.joinedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> reachedAt(DateTime? value) =>
      _is.ColumnValue(
        table.reachedAt,
        value,
      );

  _is.ColumnValue<bool, bool> unpaid(bool value) => _is.ColumnValue(
    table.unpaid,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> dismissedAt(DateTime? value) =>
      _is.ColumnValue(
        table.dismissedAt,
        value,
      );

  _is.ColumnValue<int, int> agreedShare(int? value) => _is.ColumnValue(
    table.agreedShare,
    value,
  );

  _is.ColumnValue<String, String> tripToken(String value) => _is.ColumnValue(
    table.tripToken,
    value,
  );
}

class PartyMemberTable extends _is.Table<int?> {
  PartyMemberTable({super.tableRelation}) : super(tableName: 'party_member') {
    updateTable = PartyMemberUpdateTable(this);
    partyId = _is.ColumnInt(
      'partyId',
      this,
    );
    profileId = _is.ColumnInt(
      'profileId',
      this,
    );
    riderName = _is.ColumnString(
      'riderName',
      this,
    );
    riderGender = _is.ColumnEnum(
      'riderGender',
      this,
      _is.EnumSerialization.byName,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    etaAt = _is.ColumnDateTime(
      'etaAt',
      this,
    );
    joinedAt = _is.ColumnDateTime(
      'joinedAt',
      this,
      hasDefault: true,
    );
    reachedAt = _is.ColumnDateTime(
      'reachedAt',
      this,
    );
    unpaid = _is.ColumnBool(
      'unpaid',
      this,
      hasDefault: true,
    );
    dismissedAt = _is.ColumnDateTime(
      'dismissedAt',
      this,
    );
    agreedShare = _is.ColumnInt(
      'agreedShare',
      this,
    );
    tripToken = _is.ColumnString(
      'tripToken',
      this,
    );
  }

  late final PartyMemberUpdateTable updateTable;

  late final _is.ColumnInt partyId;

  late final _is.ColumnInt profileId;

  _ilz0o8l0.ProfileTable? _profile;

  /// Who sits in the seat, when the member booked it for someone else.
  late final _is.ColumnString riderName;

  late final _is.ColumnEnum<_i7sh9gcj.Gender> riderGender;

  late final _is.ColumnEnum<_iolegqnm.MemberStatus> status;

  late final _is.ColumnDateTime etaAt;

  late final _is.ColumnDateTime joinedAt;

  late final _is.ColumnDateTime reachedAt;

  /// The leader said this member did not pay their share.
  late final _is.ColumnBool unpaid;

  /// Set when the member closes the ride summary.
  late final _is.ColumnDateTime dismissedAt;

  /// The share in paise this member last agreed to when checking in.
  late final _is.ColumnInt agreedShare;

  /// Unguessable key for the trip page sent to the emergency contact.
  late final _is.ColumnString tripToken;

  _ilz0o8l0.ProfileTable get profile {
    if (_profile != null) return _profile!;
    _profile = _is.createRelationTable(
      relationFieldName: 'profile',
      field: PartyMember.t.profileId,
      foreignField: _ilz0o8l0.Profile.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ilz0o8l0.ProfileTable(tableRelation: foreignTableRelation),
    );
    return _profile!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    partyId,
    profileId,
    riderName,
    riderGender,
    status,
    etaAt,
    joinedAt,
    reachedAt,
    unpaid,
    dismissedAt,
    agreedShare,
    tripToken,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'profile') {
      return profile;
    }
    return null;
  }
}

class PartyMemberInclude extends _is.IncludeObject {
  PartyMemberInclude._({_ilz0o8l0.ProfileInclude? profile}) {
    _profile = profile;
  }

  _ilz0o8l0.ProfileInclude? _profile;

  @override
  Map<String, _is.Include?> get includes => {'profile': _profile};

  @override
  _is.Table<int?> get table => PartyMember.t;
}

class PartyMemberIncludeList extends _is.IncludeList {
  PartyMemberIncludeList._({
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PartyMember.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PartyMember.t;
}

class PartyMemberRepository {
  const PartyMemberRepository._();

  final attachRow = const PartyMemberAttachRowRepository._();

  /// Returns a list of [PartyMember]s matching the given query parameters.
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
  Future<List<PartyMember>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    _is.Transaction? transaction,
    PartyMemberInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PartyMember>(
      where: where?.call(PartyMember.t),
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PartyMember]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PartyMember.t`.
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
  _ida.Stream<List<PartyMember>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    PartyMemberInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PartyMember>(
      where: where?.call(PartyMember.t),
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PartyMember] matching the given query parameters.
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
  Future<PartyMember?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    int? offset,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    _is.Transaction? transaction,
    PartyMemberInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PartyMember>(
      where: where?.call(PartyMember.t),
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PartyMember] by its [id] or null if no such row exists.
  Future<PartyMember?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    PartyMemberInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PartyMember>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PartyMember]s in the list and returns the inserted rows.
  ///
  /// The returned [PartyMember]s will have their `id` fields set.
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
  Future<List<PartyMember>> insert(
    _is.DatabaseSession session,
    List<PartyMember> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PartyMember>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PartyMember] and returns the inserted row.
  ///
  /// The returned [PartyMember] will have its `id` field set.
  Future<PartyMember> insertRow(
    _is.DatabaseSession session,
    PartyMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PartyMember>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PartyMember]s in the list and returns the resulting rows.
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
  /// The returned [PartyMember]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PartyMember>> upsert(
    _is.DatabaseSession session,
    List<PartyMember> rows, {
    required _is.ColumnSelections<PartyMemberTable> conflictColumns,
    _is.ColumnSelections<PartyMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<PartyMemberTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PartyMember>(
      rows,
      conflictColumns: conflictColumns(PartyMember.t),
      updateColumns: updateColumns?.call(PartyMember.t),
      updateWhere: updateWhere?.call(PartyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PartyMember] and returns the resulting row.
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
  /// The returned [PartyMember] will have its `id` field set.
  Future<PartyMember?> upsertRow(
    _is.DatabaseSession session,
    PartyMember row, {
    required _is.ColumnSelections<PartyMemberTable> conflictColumns,
    _is.ColumnSelections<PartyMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<PartyMemberTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PartyMember>(
      row,
      conflictColumns: conflictColumns(PartyMember.t),
      updateColumns: updateColumns?.call(PartyMember.t),
      updateWhere: updateWhere?.call(PartyMember.t),
      transaction: transaction,
    );
  }

  /// Updates all [PartyMember]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PartyMember>> update(
    _is.DatabaseSession session,
    List<PartyMember> rows, {
    _is.ColumnSelections<PartyMemberTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PartyMember>(
      rows,
      columns: columns?.call(PartyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PartyMember]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PartyMember> updateRow(
    _is.DatabaseSession session,
    PartyMember row, {
    _is.ColumnSelections<PartyMemberTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PartyMember>(
      row,
      columns: columns?.call(PartyMember.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PartyMember] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PartyMember?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PartyMemberUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PartyMember>(
      id,
      columnValues: columnValues(PartyMember.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PartyMember]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PartyMember>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PartyMemberUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PartyMemberTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PartyMember>(
      columnValues: columnValues(PartyMember.t.updateTable),
      where: where(PartyMember.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PartyMember]s in the list and returns the deleted rows.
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
  Future<List<PartyMember>> delete(
    _is.DatabaseSession session,
    List<PartyMember> rows, {
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PartyMember>(
      rows,
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PartyMember].
  Future<PartyMember> deleteRow(
    _is.DatabaseSession session,
    PartyMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PartyMember>(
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
  Future<List<PartyMember>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PartyMemberTable> where,
    _is.OrderByBuilder<PartyMemberTable>? orderBy,
    _is.OrderByListBuilder<PartyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PartyMember>(
      where: where(PartyMember.t),
      orderBy: orderBy?.call(PartyMember.t),
      orderByList: orderByList?.call(PartyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyMemberTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PartyMember>(
      where: where?.call(PartyMember.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PartyMember] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PartyMemberTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PartyMember>(
      where: where(PartyMember.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PartyMemberAttachRowRepository {
  const PartyMemberAttachRowRepository._();

  /// Creates a relation between the given [PartyMember] and [Profile]
  /// by setting the [PartyMember]'s foreign key `profileId` to refer to the [Profile].
  Future<void> profile(
    _is.DatabaseSession session,
    PartyMember partyMember,
    _ilz0o8l0.Profile profile, {
    _is.Transaction? transaction,
  }) async {
    if (partyMember.id == null) {
      throw ArgumentError.notNull('partyMember.id');
    }
    if (profile.id == null) {
      throw ArgumentError.notNull('profile.id');
    }

    var $partyMember = partyMember.copyWith(profileId: profile.id);
    await session.db.updateRow<PartyMember>(
      $partyMember,
      columns: [PartyMember.t.profileId],
      transaction: transaction,
    );
  }
}
