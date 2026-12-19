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

/// The area someone in a group is heading to. Never the exact place.
abstract class GroupGoing
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  GroupGoing._({
    this.id,
    required this.placeId,
    required this.profileId,
    required this.areaId,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory GroupGoing({
    int? id,
    required int placeId,
    required int profileId,
    required int areaId,
    DateTime? updatedAt,
  }) = _GroupGoingImpl;

  factory GroupGoing.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroupGoing(
      id: jsonSerialization['id'] as int?,
      placeId: jsonSerialization['placeId'] as int,
      profileId: jsonSerialization['profileId'] as int,
      areaId: jsonSerialization['areaId'] as int,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = GroupGoingTable();

  static const db = GroupGoingRepository._();

  @override
  int? id;

  int placeId;

  int profileId;

  int areaId;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [GroupGoing]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GroupGoing copyWith({
    int? id,
    int? placeId,
    int? profileId,
    int? areaId,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroupGoing',
      if (id != null) 'id': id,
      'placeId': placeId,
      'profileId': profileId,
      'areaId': areaId,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static GroupGoingInclude include() {
    return GroupGoingInclude._();
  }

  static GroupGoingIncludeList includeList({
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    GroupGoingInclude? include,
  }) {
    return GroupGoingIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GroupGoingImpl extends GroupGoing {
  _GroupGoingImpl({
    int? id,
    required int placeId,
    required int profileId,
    required int areaId,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         placeId: placeId,
         profileId: profileId,
         areaId: areaId,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [GroupGoing]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GroupGoing copyWith({
    Object? id = _Undefined,
    int? placeId,
    int? profileId,
    int? areaId,
    DateTime? updatedAt,
  }) {
    return GroupGoing(
      id: id is int? ? id : this.id,
      placeId: placeId ?? this.placeId,
      profileId: profileId ?? this.profileId,
      areaId: areaId ?? this.areaId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class GroupGoingUpdateTable extends _is.UpdateTable<GroupGoingTable> {
  GroupGoingUpdateTable(super.table);

  _is.ColumnValue<int, int> placeId(int value) => _is.ColumnValue(
    table.placeId,
    value,
  );

  _is.ColumnValue<int, int> profileId(int value) => _is.ColumnValue(
    table.profileId,
    value,
  );

  _is.ColumnValue<int, int> areaId(int value) => _is.ColumnValue(
    table.areaId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class GroupGoingTable extends _is.Table<int?> {
  GroupGoingTable({super.tableRelation}) : super(tableName: 'group_going') {
    updateTable = GroupGoingUpdateTable(this);
    placeId = _is.ColumnInt(
      'placeId',
      this,
    );
    profileId = _is.ColumnInt(
      'profileId',
      this,
    );
    areaId = _is.ColumnInt(
      'areaId',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final GroupGoingUpdateTable updateTable;

  late final _is.ColumnInt placeId;

  late final _is.ColumnInt profileId;

  late final _is.ColumnInt areaId;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    placeId,
    profileId,
    areaId,
    updatedAt,
  ];
}

class GroupGoingInclude extends _is.IncludeObject {
  GroupGoingInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => GroupGoing.t;
}

class GroupGoingIncludeList extends _is.IncludeList {
  GroupGoingIncludeList._({
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GroupGoing.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => GroupGoing.t;
}

class GroupGoingRepository {
  const GroupGoingRepository._();

  /// Returns a list of [GroupGoing]s matching the given query parameters.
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
  Future<List<GroupGoing>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GroupGoing>(
      where: where?.call(GroupGoing.t),
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GroupGoing]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `GroupGoing.t`.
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
  _ida.Stream<List<GroupGoing>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GroupGoing>(
      where: where?.call(GroupGoing.t),
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GroupGoing] matching the given query parameters.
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
  Future<GroupGoing?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    int? offset,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GroupGoing>(
      where: where?.call(GroupGoing.t),
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GroupGoing] by its [id] or null if no such row exists.
  Future<GroupGoing?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GroupGoing>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GroupGoing]s in the list and returns the inserted rows.
  ///
  /// The returned [GroupGoing]s will have their `id` fields set.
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
  Future<List<GroupGoing>> insert(
    _is.DatabaseSession session,
    List<GroupGoing> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GroupGoing>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GroupGoing] and returns the inserted row.
  ///
  /// The returned [GroupGoing] will have its `id` field set.
  Future<GroupGoing> insertRow(
    _is.DatabaseSession session,
    GroupGoing row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GroupGoing>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GroupGoing]s in the list and returns the resulting rows.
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
  /// The returned [GroupGoing]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupGoing>> upsert(
    _is.DatabaseSession session,
    List<GroupGoing> rows, {
    required _is.ColumnSelections<GroupGoingTable> conflictColumns,
    _is.ColumnSelections<GroupGoingTable>? updateColumns,
    _is.WhereExpressionBuilder<GroupGoingTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GroupGoing>(
      rows,
      conflictColumns: conflictColumns(GroupGoing.t),
      updateColumns: updateColumns?.call(GroupGoing.t),
      updateWhere: updateWhere?.call(GroupGoing.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GroupGoing] and returns the resulting row.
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
  /// The returned [GroupGoing] will have its `id` field set.
  Future<GroupGoing?> upsertRow(
    _is.DatabaseSession session,
    GroupGoing row, {
    required _is.ColumnSelections<GroupGoingTable> conflictColumns,
    _is.ColumnSelections<GroupGoingTable>? updateColumns,
    _is.WhereExpressionBuilder<GroupGoingTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GroupGoing>(
      row,
      conflictColumns: conflictColumns(GroupGoing.t),
      updateColumns: updateColumns?.call(GroupGoing.t),
      updateWhere: updateWhere?.call(GroupGoing.t),
      transaction: transaction,
    );
  }

  /// Updates all [GroupGoing]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupGoing>> update(
    _is.DatabaseSession session,
    List<GroupGoing> rows, {
    _is.ColumnSelections<GroupGoingTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GroupGoing>(
      rows,
      columns: columns?.call(GroupGoing.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GroupGoing]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GroupGoing> updateRow(
    _is.DatabaseSession session,
    GroupGoing row, {
    _is.ColumnSelections<GroupGoingTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GroupGoing>(
      row,
      columns: columns?.call(GroupGoing.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GroupGoing] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GroupGoing?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<GroupGoingUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GroupGoing>(
      id,
      columnValues: columnValues(GroupGoing.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GroupGoing]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupGoing>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GroupGoingUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GroupGoingTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GroupGoing>(
      columnValues: columnValues(GroupGoing.t.updateTable),
      where: where(GroupGoing.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GroupGoing]s in the list and returns the deleted rows.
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
  Future<List<GroupGoing>> delete(
    _is.DatabaseSession session,
    List<GroupGoing> rows, {
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GroupGoing>(
      rows,
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GroupGoing].
  Future<GroupGoing> deleteRow(
    _is.DatabaseSession session,
    GroupGoing row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GroupGoing>(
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
  Future<List<GroupGoing>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroupGoingTable> where,
    _is.OrderByBuilder<GroupGoingTable>? orderBy,
    _is.OrderByListBuilder<GroupGoingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GroupGoing>(
      where: where(GroupGoing.t),
      orderBy: orderBy?.call(GroupGoing.t),
      orderByList: orderByList?.call(GroupGoing.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroupGoingTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GroupGoing>(
      where: where?.call(GroupGoing.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GroupGoing] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroupGoingTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GroupGoing>(
      where: where(GroupGoing.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
