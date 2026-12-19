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
import 'profile.dart' as _ilz0o8l0;

/// Keeps two people out of each other's parties, whoever blocked whom.
abstract class Block implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Block._({
    this.id,
    required this.blockerId,
    required this.blockedId,
    this.blocked,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Block({
    int? id,
    required int blockerId,
    required int blockedId,
    _ilz0o8l0.Profile? blocked,
    DateTime? createdAt,
  }) = _BlockImpl;

  factory Block.fromJson(Map<String, dynamic> jsonSerialization) {
    return Block(
      id: jsonSerialization['id'] as int?,
      blockerId: jsonSerialization['blockerId'] as int,
      blockedId: jsonSerialization['blockedId'] as int,
      blocked: jsonSerialization['blocked'] == null
          ? null
          : _i8h64kwd.Protocol().deserialize<_ilz0o8l0.Profile>(
              jsonSerialization['blocked'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = BlockTable();

  static const db = BlockRepository._();

  @override
  int? id;

  int blockerId;

  int blockedId;

  _ilz0o8l0.Profile? blocked;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Block]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Block copyWith({
    int? id,
    int? blockerId,
    int? blockedId,
    _ilz0o8l0.Profile? blocked = const _UndefinedBlock$blocked(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Block',
      if (id != null) 'id': id,
      'blockerId': blockerId,
      'blockedId': blockedId,
      if (blocked != null) 'blocked': blocked?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static BlockInclude include({_ilz0o8l0.ProfileInclude? blocked}) {
    return BlockInclude._(blocked: blocked);
  }

  static BlockIncludeList includeList({
    _is.WhereExpressionBuilder<BlockTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    BlockInclude? include,
  }) {
    return BlockIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedBlock$blocked extends _is.UndefinedSentinel
    implements _ilz0o8l0.Profile {
  const _UndefinedBlock$blocked();
}

class _BlockImpl extends Block {
  _BlockImpl({
    int? id,
    required int blockerId,
    required int blockedId,
    _ilz0o8l0.Profile? blocked,
    DateTime? createdAt,
  }) : super._(
         id: id,
         blockerId: blockerId,
         blockedId: blockedId,
         blocked: blocked,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Block]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Block copyWith({
    Object? id = _Undefined,
    int? blockerId,
    int? blockedId,
    _ilz0o8l0.Profile? blocked = const _UndefinedBlock$blocked(),
    DateTime? createdAt,
  }) {
    return Block(
      id: id is int? ? id : this.id,
      blockerId: blockerId ?? this.blockerId,
      blockedId: blockedId ?? this.blockedId,
      blocked: blocked is _is.UndefinedSentinel
          ? this.blocked?.copyWith()
          : blocked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BlockUpdateTable extends _is.UpdateTable<BlockTable> {
  BlockUpdateTable(super.table);

  _is.ColumnValue<int, int> blockerId(int value) => _is.ColumnValue(
    table.blockerId,
    value,
  );

  _is.ColumnValue<int, int> blockedId(int value) => _is.ColumnValue(
    table.blockedId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class BlockTable extends _is.Table<int?> {
  BlockTable({super.tableRelation}) : super(tableName: 'block') {
    updateTable = BlockUpdateTable(this);
    blockerId = _is.ColumnInt(
      'blockerId',
      this,
    );
    blockedId = _is.ColumnInt(
      'blockedId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final BlockUpdateTable updateTable;

  late final _is.ColumnInt blockerId;

  late final _is.ColumnInt blockedId;

  _ilz0o8l0.ProfileTable? _blocked;

  late final _is.ColumnDateTime createdAt;

  _ilz0o8l0.ProfileTable get blocked {
    if (_blocked != null) return _blocked!;
    _blocked = _is.createRelationTable(
      relationFieldName: 'blocked',
      field: Block.t.blockedId,
      foreignField: _ilz0o8l0.Profile.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ilz0o8l0.ProfileTable(tableRelation: foreignTableRelation),
    );
    return _blocked!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    blockerId,
    blockedId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'blocked') {
      return blocked;
    }
    return null;
  }
}

class BlockInclude extends _is.IncludeObject {
  BlockInclude._({_ilz0o8l0.ProfileInclude? blocked}) {
    _blocked = blocked;
  }

  _ilz0o8l0.ProfileInclude? _blocked;

  @override
  Map<String, _is.Include?> get includes => {'blocked': _blocked};

  @override
  _is.Table<int?> get table => Block.t;
}

class BlockIncludeList extends _is.IncludeList {
  BlockIncludeList._({
    _is.WhereExpressionBuilder<BlockTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Block.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Block.t;
}

class BlockRepository {
  const BlockRepository._();

  final attachRow = const BlockAttachRowRepository._();

  /// Returns a list of [Block]s matching the given query parameters.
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
  Future<List<Block>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BlockTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    _is.Transaction? transaction,
    BlockInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Block>(
      where: where?.call(Block.t),
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Block]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Block.t`.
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
  _ida.Stream<List<Block>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BlockTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    BlockInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Block>(
      where: where?.call(Block.t),
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Block] matching the given query parameters.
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
  Future<Block?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BlockTable>? where,
    int? offset,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    _is.Transaction? transaction,
    BlockInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Block>(
      where: where?.call(Block.t),
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Block] by its [id] or null if no such row exists.
  Future<Block?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    BlockInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Block>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Block]s in the list and returns the inserted rows.
  ///
  /// The returned [Block]s will have their `id` fields set.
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
  Future<List<Block>> insert(
    _is.DatabaseSession session,
    List<Block> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Block>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Block] and returns the inserted row.
  ///
  /// The returned [Block] will have its `id` field set.
  Future<Block> insertRow(
    _is.DatabaseSession session,
    Block row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Block>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Block]s in the list and returns the resulting rows.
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
  /// The returned [Block]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Block>> upsert(
    _is.DatabaseSession session,
    List<Block> rows, {
    required _is.ColumnSelections<BlockTable> conflictColumns,
    _is.ColumnSelections<BlockTable>? updateColumns,
    _is.WhereExpressionBuilder<BlockTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Block>(
      rows,
      conflictColumns: conflictColumns(Block.t),
      updateColumns: updateColumns?.call(Block.t),
      updateWhere: updateWhere?.call(Block.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Block] and returns the resulting row.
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
  /// The returned [Block] will have its `id` field set.
  Future<Block?> upsertRow(
    _is.DatabaseSession session,
    Block row, {
    required _is.ColumnSelections<BlockTable> conflictColumns,
    _is.ColumnSelections<BlockTable>? updateColumns,
    _is.WhereExpressionBuilder<BlockTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Block>(
      row,
      conflictColumns: conflictColumns(Block.t),
      updateColumns: updateColumns?.call(Block.t),
      updateWhere: updateWhere?.call(Block.t),
      transaction: transaction,
    );
  }

  /// Updates all [Block]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Block>> update(
    _is.DatabaseSession session,
    List<Block> rows, {
    _is.ColumnSelections<BlockTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Block>(
      rows,
      columns: columns?.call(Block.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Block]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Block> updateRow(
    _is.DatabaseSession session,
    Block row, {
    _is.ColumnSelections<BlockTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Block>(
      row,
      columns: columns?.call(Block.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Block] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Block?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<BlockUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Block>(
      id,
      columnValues: columnValues(Block.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Block]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Block>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BlockUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BlockTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Block>(
      columnValues: columnValues(Block.t.updateTable),
      where: where(Block.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Block]s in the list and returns the deleted rows.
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
  Future<List<Block>> delete(
    _is.DatabaseSession session,
    List<Block> rows, {
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Block>(
      rows,
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Block].
  Future<Block> deleteRow(
    _is.DatabaseSession session,
    Block row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Block>(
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
  Future<List<Block>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BlockTable> where,
    _is.OrderByBuilder<BlockTable>? orderBy,
    _is.OrderByListBuilder<BlockTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Block>(
      where: where(Block.t),
      orderBy: orderBy?.call(Block.t),
      orderByList: orderByList?.call(Block.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BlockTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Block>(
      where: where?.call(Block.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Block] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BlockTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Block>(
      where: where(Block.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class BlockAttachRowRepository {
  const BlockAttachRowRepository._();

  /// Creates a relation between the given [Block] and [Profile]
  /// by setting the [Block]'s foreign key `blockedId` to refer to the [Profile].
  Future<void> blocked(
    _is.DatabaseSession session,
    Block block,
    _ilz0o8l0.Profile blocked, {
    _is.Transaction? transaction,
  }) async {
    if (block.id == null) {
      throw ArgumentError.notNull('block.id');
    }
    if (blocked.id == null) {
      throw ArgumentError.notNull('blocked.id');
    }

    var $block = block.copyWith(blockedId: blocked.id);
    await session.db.updateRow<Block>(
      $block,
      columns: [Block.t.blockedId],
      transaction: transaction,
    );
  }
}
