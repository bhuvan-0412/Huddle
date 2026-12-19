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

/// A pending college or work email verification code. Server only.
abstract class EmailCheck
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  EmailCheck._({
    this.id,
    required this.profileId,
    required this.email,
    required this.codeHash,
    required this.expiresAt,
    int? attempts,
    DateTime? createdAt,
  }) : attempts = attempts ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory EmailCheck({
    int? id,
    required int profileId,
    required String email,
    required String codeHash,
    required DateTime expiresAt,
    int? attempts,
    DateTime? createdAt,
  }) = _EmailCheckImpl;

  factory EmailCheck.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmailCheck(
      id: jsonSerialization['id'] as int?,
      profileId: jsonSerialization['profileId'] as int,
      email: jsonSerialization['email'] as String,
      codeHash: jsonSerialization['codeHash'] as String,
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      attempts: jsonSerialization['attempts'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = EmailCheckTable();

  static const db = EmailCheckRepository._();

  @override
  int? id;

  int profileId;

  String email;

  String codeHash;

  DateTime expiresAt;

  int attempts;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [EmailCheck]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  EmailCheck copyWith({
    int? id,
    int? profileId,
    String? email,
    String? codeHash,
    DateTime? expiresAt,
    int? attempts,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmailCheck',
      if (id != null) 'id': id,
      'profileId': profileId,
      'email': email,
      'codeHash': codeHash,
      'expiresAt': expiresAt.toJson(),
      'attempts': attempts,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static EmailCheckInclude include() {
    return EmailCheckInclude._();
  }

  static EmailCheckIncludeList includeList({
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    EmailCheckInclude? include,
  }) {
    return EmailCheckIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmailCheckImpl extends EmailCheck {
  _EmailCheckImpl({
    int? id,
    required int profileId,
    required String email,
    required String codeHash,
    required DateTime expiresAt,
    int? attempts,
    DateTime? createdAt,
  }) : super._(
         id: id,
         profileId: profileId,
         email: email,
         codeHash: codeHash,
         expiresAt: expiresAt,
         attempts: attempts,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [EmailCheck]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  EmailCheck copyWith({
    Object? id = _Undefined,
    int? profileId,
    String? email,
    String? codeHash,
    DateTime? expiresAt,
    int? attempts,
    DateTime? createdAt,
  }) {
    return EmailCheck(
      id: id is int? ? id : this.id,
      profileId: profileId ?? this.profileId,
      email: email ?? this.email,
      codeHash: codeHash ?? this.codeHash,
      expiresAt: expiresAt ?? this.expiresAt,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class EmailCheckUpdateTable extends _is.UpdateTable<EmailCheckTable> {
  EmailCheckUpdateTable(super.table);

  _is.ColumnValue<int, int> profileId(int value) => _is.ColumnValue(
    table.profileId,
    value,
  );

  _is.ColumnValue<String, String> email(String value) => _is.ColumnValue(
    table.email,
    value,
  );

  _is.ColumnValue<String, String> codeHash(String value) => _is.ColumnValue(
    table.codeHash,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<int, int> attempts(int value) => _is.ColumnValue(
    table.attempts,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class EmailCheckTable extends _is.Table<int?> {
  EmailCheckTable({super.tableRelation}) : super(tableName: 'email_check') {
    updateTable = EmailCheckUpdateTable(this);
    profileId = _is.ColumnInt(
      'profileId',
      this,
    );
    email = _is.ColumnString(
      'email',
      this,
    );
    codeHash = _is.ColumnString(
      'codeHash',
      this,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    attempts = _is.ColumnInt(
      'attempts',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final EmailCheckUpdateTable updateTable;

  late final _is.ColumnInt profileId;

  late final _is.ColumnString email;

  late final _is.ColumnString codeHash;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnInt attempts;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    profileId,
    email,
    codeHash,
    expiresAt,
    attempts,
    createdAt,
  ];
}

class EmailCheckInclude extends _is.IncludeObject {
  EmailCheckInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => EmailCheck.t;
}

class EmailCheckIncludeList extends _is.IncludeList {
  EmailCheckIncludeList._({
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EmailCheck.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => EmailCheck.t;
}

class EmailCheckRepository {
  const EmailCheckRepository._();

  /// Returns a list of [EmailCheck]s matching the given query parameters.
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
  Future<List<EmailCheck>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EmailCheck>(
      where: where?.call(EmailCheck.t),
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [EmailCheck]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `EmailCheck.t`.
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
  _ida.Stream<List<EmailCheck>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<EmailCheck>(
      where: where?.call(EmailCheck.t),
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [EmailCheck] matching the given query parameters.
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
  Future<EmailCheck?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    int? offset,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EmailCheck>(
      where: where?.call(EmailCheck.t),
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EmailCheck] by its [id] or null if no such row exists.
  Future<EmailCheck?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EmailCheck>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EmailCheck]s in the list and returns the inserted rows.
  ///
  /// The returned [EmailCheck]s will have their `id` fields set.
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
  Future<List<EmailCheck>> insert(
    _is.DatabaseSession session,
    List<EmailCheck> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<EmailCheck>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [EmailCheck] and returns the inserted row.
  ///
  /// The returned [EmailCheck] will have its `id` field set.
  Future<EmailCheck> insertRow(
    _is.DatabaseSession session,
    EmailCheck row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<EmailCheck>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [EmailCheck]s in the list and returns the resulting rows.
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
  /// The returned [EmailCheck]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EmailCheck>> upsert(
    _is.DatabaseSession session,
    List<EmailCheck> rows, {
    required _is.ColumnSelections<EmailCheckTable> conflictColumns,
    _is.ColumnSelections<EmailCheckTable>? updateColumns,
    _is.WhereExpressionBuilder<EmailCheckTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<EmailCheck>(
      rows,
      conflictColumns: conflictColumns(EmailCheck.t),
      updateColumns: updateColumns?.call(EmailCheck.t),
      updateWhere: updateWhere?.call(EmailCheck.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [EmailCheck] and returns the resulting row.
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
  /// The returned [EmailCheck] will have its `id` field set.
  Future<EmailCheck?> upsertRow(
    _is.DatabaseSession session,
    EmailCheck row, {
    required _is.ColumnSelections<EmailCheckTable> conflictColumns,
    _is.ColumnSelections<EmailCheckTable>? updateColumns,
    _is.WhereExpressionBuilder<EmailCheckTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<EmailCheck>(
      row,
      conflictColumns: conflictColumns(EmailCheck.t),
      updateColumns: updateColumns?.call(EmailCheck.t),
      updateWhere: updateWhere?.call(EmailCheck.t),
      transaction: transaction,
    );
  }

  /// Updates all [EmailCheck]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EmailCheck>> update(
    _is.DatabaseSession session,
    List<EmailCheck> rows, {
    _is.ColumnSelections<EmailCheckTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<EmailCheck>(
      rows,
      columns: columns?.call(EmailCheck.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [EmailCheck]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EmailCheck> updateRow(
    _is.DatabaseSession session,
    EmailCheck row, {
    _is.ColumnSelections<EmailCheckTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<EmailCheck>(
      row,
      columns: columns?.call(EmailCheck.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EmailCheck] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EmailCheck?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<EmailCheckUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<EmailCheck>(
      id,
      columnValues: columnValues(EmailCheck.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EmailCheck]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EmailCheck>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<EmailCheckUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<EmailCheckTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<EmailCheck>(
      columnValues: columnValues(EmailCheck.t.updateTable),
      where: where(EmailCheck.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [EmailCheck]s in the list and returns the deleted rows.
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
  Future<List<EmailCheck>> delete(
    _is.DatabaseSession session,
    List<EmailCheck> rows, {
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<EmailCheck>(
      rows,
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [EmailCheck].
  Future<EmailCheck> deleteRow(
    _is.DatabaseSession session,
    EmailCheck row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EmailCheck>(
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
  Future<List<EmailCheck>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EmailCheckTable> where,
    _is.OrderByBuilder<EmailCheckTable>? orderBy,
    _is.OrderByListBuilder<EmailCheckTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<EmailCheck>(
      where: where(EmailCheck.t),
      orderBy: orderBy?.call(EmailCheck.t),
      orderByList: orderByList?.call(EmailCheck.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EmailCheckTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<EmailCheck>(
      where: where?.call(EmailCheck.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EmailCheck] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EmailCheckTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EmailCheck>(
      where: where(EmailCheck.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
