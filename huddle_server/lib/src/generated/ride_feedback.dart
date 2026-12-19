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

/// One person's answer after a shared ride. Only totals are ever shown.
abstract class RideFeedback
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RideFeedback._({
    this.id,
    required this.partyId,
    required this.profileId,
    required this.again,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RideFeedback({
    int? id,
    required int partyId,
    required int profileId,
    required bool again,
    DateTime? createdAt,
  }) = _RideFeedbackImpl;

  factory RideFeedback.fromJson(Map<String, dynamic> jsonSerialization) {
    return RideFeedback(
      id: jsonSerialization['id'] as int?,
      partyId: jsonSerialization['partyId'] as int,
      profileId: jsonSerialization['profileId'] as int,
      again: _is.BoolJsonExtension.fromJson(jsonSerialization['again']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RideFeedbackTable();

  static const db = RideFeedbackRepository._();

  @override
  int? id;

  int partyId;

  int profileId;

  /// Whether they would use Huddle again.
  bool again;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RideFeedback]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RideFeedback copyWith({
    int? id,
    int? partyId,
    int? profileId,
    bool? again,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RideFeedback',
      if (id != null) 'id': id,
      'partyId': partyId,
      'profileId': profileId,
      'again': again,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static RideFeedbackInclude include() {
    return RideFeedbackInclude._();
  }

  static RideFeedbackIncludeList includeList({
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    RideFeedbackInclude? include,
  }) {
    return RideFeedbackIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideFeedbackImpl extends RideFeedback {
  _RideFeedbackImpl({
    int? id,
    required int partyId,
    required int profileId,
    required bool again,
    DateTime? createdAt,
  }) : super._(
         id: id,
         partyId: partyId,
         profileId: profileId,
         again: again,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RideFeedback]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RideFeedback copyWith({
    Object? id = _Undefined,
    int? partyId,
    int? profileId,
    bool? again,
    DateTime? createdAt,
  }) {
    return RideFeedback(
      id: id is int? ? id : this.id,
      partyId: partyId ?? this.partyId,
      profileId: profileId ?? this.profileId,
      again: again ?? this.again,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RideFeedbackUpdateTable extends _is.UpdateTable<RideFeedbackTable> {
  RideFeedbackUpdateTable(super.table);

  _is.ColumnValue<int, int> partyId(int value) => _is.ColumnValue(
    table.partyId,
    value,
  );

  _is.ColumnValue<int, int> profileId(int value) => _is.ColumnValue(
    table.profileId,
    value,
  );

  _is.ColumnValue<bool, bool> again(bool value) => _is.ColumnValue(
    table.again,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RideFeedbackTable extends _is.Table<int?> {
  RideFeedbackTable({super.tableRelation}) : super(tableName: 'ride_feedback') {
    updateTable = RideFeedbackUpdateTable(this);
    partyId = _is.ColumnInt(
      'partyId',
      this,
    );
    profileId = _is.ColumnInt(
      'profileId',
      this,
    );
    again = _is.ColumnBool(
      'again',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RideFeedbackUpdateTable updateTable;

  late final _is.ColumnInt partyId;

  late final _is.ColumnInt profileId;

  /// Whether they would use Huddle again.
  late final _is.ColumnBool again;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    partyId,
    profileId,
    again,
    createdAt,
  ];
}

class RideFeedbackInclude extends _is.IncludeObject {
  RideFeedbackInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RideFeedback.t;
}

class RideFeedbackIncludeList extends _is.IncludeList {
  RideFeedbackIncludeList._({
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RideFeedback.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RideFeedback.t;
}

class RideFeedbackRepository {
  const RideFeedbackRepository._();

  /// Returns a list of [RideFeedback]s matching the given query parameters.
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
  Future<List<RideFeedback>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RideFeedback>(
      where: where?.call(RideFeedback.t),
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RideFeedback]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RideFeedback.t`.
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
  _ida.Stream<List<RideFeedback>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RideFeedback>(
      where: where?.call(RideFeedback.t),
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RideFeedback] matching the given query parameters.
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
  Future<RideFeedback?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    int? offset,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RideFeedback>(
      where: where?.call(RideFeedback.t),
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RideFeedback] by its [id] or null if no such row exists.
  Future<RideFeedback?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RideFeedback>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RideFeedback]s in the list and returns the inserted rows.
  ///
  /// The returned [RideFeedback]s will have their `id` fields set.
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
  Future<List<RideFeedback>> insert(
    _is.DatabaseSession session,
    List<RideFeedback> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RideFeedback>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RideFeedback] and returns the inserted row.
  ///
  /// The returned [RideFeedback] will have its `id` field set.
  Future<RideFeedback> insertRow(
    _is.DatabaseSession session,
    RideFeedback row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RideFeedback>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RideFeedback]s in the list and returns the resulting rows.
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
  /// The returned [RideFeedback]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideFeedback>> upsert(
    _is.DatabaseSession session,
    List<RideFeedback> rows, {
    required _is.ColumnSelections<RideFeedbackTable> conflictColumns,
    _is.ColumnSelections<RideFeedbackTable>? updateColumns,
    _is.WhereExpressionBuilder<RideFeedbackTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RideFeedback>(
      rows,
      conflictColumns: conflictColumns(RideFeedback.t),
      updateColumns: updateColumns?.call(RideFeedback.t),
      updateWhere: updateWhere?.call(RideFeedback.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RideFeedback] and returns the resulting row.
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
  /// The returned [RideFeedback] will have its `id` field set.
  Future<RideFeedback?> upsertRow(
    _is.DatabaseSession session,
    RideFeedback row, {
    required _is.ColumnSelections<RideFeedbackTable> conflictColumns,
    _is.ColumnSelections<RideFeedbackTable>? updateColumns,
    _is.WhereExpressionBuilder<RideFeedbackTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RideFeedback>(
      row,
      conflictColumns: conflictColumns(RideFeedback.t),
      updateColumns: updateColumns?.call(RideFeedback.t),
      updateWhere: updateWhere?.call(RideFeedback.t),
      transaction: transaction,
    );
  }

  /// Updates all [RideFeedback]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideFeedback>> update(
    _is.DatabaseSession session,
    List<RideFeedback> rows, {
    _is.ColumnSelections<RideFeedbackTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RideFeedback>(
      rows,
      columns: columns?.call(RideFeedback.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RideFeedback]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RideFeedback> updateRow(
    _is.DatabaseSession session,
    RideFeedback row, {
    _is.ColumnSelections<RideFeedbackTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RideFeedback>(
      row,
      columns: columns?.call(RideFeedback.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RideFeedback] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RideFeedback?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RideFeedbackUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RideFeedback>(
      id,
      columnValues: columnValues(RideFeedback.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RideFeedback]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideFeedback>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RideFeedbackUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RideFeedbackTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RideFeedback>(
      columnValues: columnValues(RideFeedback.t.updateTable),
      where: where(RideFeedback.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RideFeedback]s in the list and returns the deleted rows.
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
  Future<List<RideFeedback>> delete(
    _is.DatabaseSession session,
    List<RideFeedback> rows, {
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RideFeedback>(
      rows,
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RideFeedback].
  Future<RideFeedback> deleteRow(
    _is.DatabaseSession session,
    RideFeedback row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RideFeedback>(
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
  Future<List<RideFeedback>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideFeedbackTable> where,
    _is.OrderByBuilder<RideFeedbackTable>? orderBy,
    _is.OrderByListBuilder<RideFeedbackTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RideFeedback>(
      where: where(RideFeedback.t),
      orderBy: orderBy?.call(RideFeedback.t),
      orderByList: orderByList?.call(RideFeedback.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideFeedbackTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RideFeedback>(
      where: where?.call(RideFeedback.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RideFeedback] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideFeedbackTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RideFeedback>(
      where: where(RideFeedback.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
