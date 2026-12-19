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

/// Tracks which profiles have opened a group using its random code.
abstract class GroupAccess
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  GroupAccess._({
    this.id,
    required this.placeId,
    required this.profileId,
    DateTime? grantedAt,
  }) : grantedAt = grantedAt ?? DateTime.now();

  factory GroupAccess({
    int? id,
    required int placeId,
    required int profileId,
    DateTime? grantedAt,
  }) = _GroupAccessImpl;

  factory GroupAccess.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroupAccess(
      id: jsonSerialization['id'] as int?,
      placeId: jsonSerialization['placeId'] as int,
      profileId: jsonSerialization['profileId'] as int,
      grantedAt: jsonSerialization['grantedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['grantedAt']),
    );
  }

  static final t = GroupAccessTable();

  static const db = GroupAccessRepository._();

  @override
  int? id;

  int placeId;

  int profileId;

  DateTime grantedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [GroupAccess]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GroupAccess copyWith({
    int? id,
    int? placeId,
    int? profileId,
    DateTime? grantedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroupAccess',
      if (id != null) 'id': id,
      'placeId': placeId,
      'profileId': profileId,
      'grantedAt': grantedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static GroupAccessInclude include() {
    return GroupAccessInclude._();
  }

  static GroupAccessIncludeList includeList({
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    GroupAccessInclude? include,
  }) {
    return GroupAccessIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GroupAccessImpl extends GroupAccess {
  _GroupAccessImpl({
    int? id,
    required int placeId,
    required int profileId,
    DateTime? grantedAt,
  }) : super._(
         id: id,
         placeId: placeId,
         profileId: profileId,
         grantedAt: grantedAt,
       );

  /// Returns a shallow copy of this [GroupAccess]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GroupAccess copyWith({
    Object? id = _Undefined,
    int? placeId,
    int? profileId,
    DateTime? grantedAt,
  }) {
    return GroupAccess(
      id: id is int? ? id : this.id,
      placeId: placeId ?? this.placeId,
      profileId: profileId ?? this.profileId,
      grantedAt: grantedAt ?? this.grantedAt,
    );
  }
}

class GroupAccessUpdateTable extends _is.UpdateTable<GroupAccessTable> {
  GroupAccessUpdateTable(super.table);

  _is.ColumnValue<int, int> placeId(int value) => _is.ColumnValue(
    table.placeId,
    value,
  );

  _is.ColumnValue<int, int> profileId(int value) => _is.ColumnValue(
    table.profileId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> grantedAt(DateTime value) =>
      _is.ColumnValue(
        table.grantedAt,
        value,
      );
}

class GroupAccessTable extends _is.Table<int?> {
  GroupAccessTable({super.tableRelation}) : super(tableName: 'group_access') {
    updateTable = GroupAccessUpdateTable(this);
    placeId = _is.ColumnInt(
      'placeId',
      this,
    );
    profileId = _is.ColumnInt(
      'profileId',
      this,
    );
    grantedAt = _is.ColumnDateTime(
      'grantedAt',
      this,
      hasDefault: true,
    );
  }

  late final GroupAccessUpdateTable updateTable;

  late final _is.ColumnInt placeId;

  late final _is.ColumnInt profileId;

  late final _is.ColumnDateTime grantedAt;

  @override
  List<_is.Column> get columns => [
    id,
    placeId,
    profileId,
    grantedAt,
  ];
}

class GroupAccessInclude extends _is.IncludeObject {
  GroupAccessInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => GroupAccess.t;
}

class GroupAccessIncludeList extends _is.IncludeList {
  GroupAccessIncludeList._({
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GroupAccess.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => GroupAccess.t;
}

class GroupAccessRepository {
  const GroupAccessRepository._();

  /// Returns a list of [GroupAccess]s matching the given query parameters.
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
  Future<List<GroupAccess>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GroupAccess>(
      where: where?.call(GroupAccess.t),
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GroupAccess]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `GroupAccess.t`.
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
  _ida.Stream<List<GroupAccess>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GroupAccess>(
      where: where?.call(GroupAccess.t),
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GroupAccess] matching the given query parameters.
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
  Future<GroupAccess?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    int? offset,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GroupAccess>(
      where: where?.call(GroupAccess.t),
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GroupAccess] by its [id] or null if no such row exists.
  Future<GroupAccess?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GroupAccess>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GroupAccess]s in the list and returns the inserted rows.
  ///
  /// The returned [GroupAccess]s will have their `id` fields set.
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
  Future<List<GroupAccess>> insert(
    _is.DatabaseSession session,
    List<GroupAccess> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GroupAccess>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GroupAccess] and returns the inserted row.
  ///
  /// The returned [GroupAccess] will have its `id` field set.
  Future<GroupAccess> insertRow(
    _is.DatabaseSession session,
    GroupAccess row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GroupAccess>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GroupAccess]s in the list and returns the resulting rows.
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
  /// The returned [GroupAccess]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupAccess>> upsert(
    _is.DatabaseSession session,
    List<GroupAccess> rows, {
    required _is.ColumnSelections<GroupAccessTable> conflictColumns,
    _is.ColumnSelections<GroupAccessTable>? updateColumns,
    _is.WhereExpressionBuilder<GroupAccessTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GroupAccess>(
      rows,
      conflictColumns: conflictColumns(GroupAccess.t),
      updateColumns: updateColumns?.call(GroupAccess.t),
      updateWhere: updateWhere?.call(GroupAccess.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GroupAccess] and returns the resulting row.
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
  /// The returned [GroupAccess] will have its `id` field set.
  Future<GroupAccess?> upsertRow(
    _is.DatabaseSession session,
    GroupAccess row, {
    required _is.ColumnSelections<GroupAccessTable> conflictColumns,
    _is.ColumnSelections<GroupAccessTable>? updateColumns,
    _is.WhereExpressionBuilder<GroupAccessTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GroupAccess>(
      row,
      conflictColumns: conflictColumns(GroupAccess.t),
      updateColumns: updateColumns?.call(GroupAccess.t),
      updateWhere: updateWhere?.call(GroupAccess.t),
      transaction: transaction,
    );
  }

  /// Updates all [GroupAccess]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupAccess>> update(
    _is.DatabaseSession session,
    List<GroupAccess> rows, {
    _is.ColumnSelections<GroupAccessTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GroupAccess>(
      rows,
      columns: columns?.call(GroupAccess.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GroupAccess]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GroupAccess> updateRow(
    _is.DatabaseSession session,
    GroupAccess row, {
    _is.ColumnSelections<GroupAccessTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GroupAccess>(
      row,
      columns: columns?.call(GroupAccess.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GroupAccess] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GroupAccess?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<GroupAccessUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GroupAccess>(
      id,
      columnValues: columnValues(GroupAccess.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GroupAccess]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupAccess>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GroupAccessUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GroupAccessTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GroupAccess>(
      columnValues: columnValues(GroupAccess.t.updateTable),
      where: where(GroupAccess.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GroupAccess]s in the list and returns the deleted rows.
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
  Future<List<GroupAccess>> delete(
    _is.DatabaseSession session,
    List<GroupAccess> rows, {
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GroupAccess>(
      rows,
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GroupAccess].
  Future<GroupAccess> deleteRow(
    _is.DatabaseSession session,
    GroupAccess row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GroupAccess>(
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
  Future<List<GroupAccess>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroupAccessTable> where,
    _is.OrderByBuilder<GroupAccessTable>? orderBy,
    _is.OrderByListBuilder<GroupAccessTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GroupAccess>(
      where: where(GroupAccess.t),
      orderBy: orderBy?.call(GroupAccess.t),
      orderByList: orderByList?.call(GroupAccess.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupAccessTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GroupAccess>(
      where: where?.call(GroupAccess.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GroupAccess] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroupAccessTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GroupAccess>(
      where: where(GroupAccess.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
