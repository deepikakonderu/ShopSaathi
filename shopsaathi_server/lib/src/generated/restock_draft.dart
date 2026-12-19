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

abstract class RestockDraft
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RestockDraft._({
    this.id,
    required this.supplierName,
    required this.itemsJson,
    required this.summaryText,
    required this.status,
    required this.createdAt,
    this.approvedAt,
  });

  factory RestockDraft({
    int? id,
    required String supplierName,
    required String itemsJson,
    required String summaryText,
    required String status,
    required DateTime createdAt,
    DateTime? approvedAt,
  }) = _RestockDraftImpl;

  factory RestockDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return RestockDraft(
      id: jsonSerialization['id'] as int?,
      supplierName: jsonSerialization['supplierName'] as String,
      itemsJson: jsonSerialization['itemsJson'] as String,
      summaryText: jsonSerialization['summaryText'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      approvedAt: jsonSerialization['approvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['approvedAt']),
    );
  }

  static final t = RestockDraftTable();

  static const db = RestockDraftRepository._();

  @override
  int? id;

  String supplierName;

  String itemsJson;

  String summaryText;

  String status;

  DateTime createdAt;

  DateTime? approvedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RestockDraft]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RestockDraft copyWith({
    int? id,
    String? supplierName,
    String? itemsJson,
    String? summaryText,
    String? status,
    DateTime? createdAt,
    DateTime? approvedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RestockDraft',
      if (id != null) 'id': id,
      'supplierName': supplierName,
      'itemsJson': itemsJson,
      'summaryText': summaryText,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (approvedAt != null) 'approvedAt': approvedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RestockDraft',
      if (id != null) 'id': id,
      'supplierName': supplierName,
      'itemsJson': itemsJson,
      'summaryText': summaryText,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (approvedAt != null) 'approvedAt': approvedAt?.toJson(),
    };
  }

  static RestockDraftInclude include() {
    return RestockDraftInclude._();
  }

  static RestockDraftIncludeList includeList({
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    RestockDraftInclude? include,
  }) {
    return RestockDraftIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RestockDraftImpl extends RestockDraft {
  _RestockDraftImpl({
    int? id,
    required String supplierName,
    required String itemsJson,
    required String summaryText,
    required String status,
    required DateTime createdAt,
    DateTime? approvedAt,
  }) : super._(
         id: id,
         supplierName: supplierName,
         itemsJson: itemsJson,
         summaryText: summaryText,
         status: status,
         createdAt: createdAt,
         approvedAt: approvedAt,
       );

  /// Returns a shallow copy of this [RestockDraft]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RestockDraft copyWith({
    Object? id = _Undefined,
    String? supplierName,
    String? itemsJson,
    String? summaryText,
    String? status,
    DateTime? createdAt,
    DateTime? approvedAt = const _is.$UndefinedDateTime(),
  }) {
    return RestockDraft(
      id: id is int? ? id : this.id,
      supplierName: supplierName ?? this.supplierName,
      itemsJson: itemsJson ?? this.itemsJson,
      summaryText: summaryText ?? this.summaryText,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt is _is.UndefinedSentinel
          ? this.approvedAt
          : approvedAt,
    );
  }
}

class RestockDraftUpdateTable extends _is.UpdateTable<RestockDraftTable> {
  RestockDraftUpdateTable(super.table);

  _is.ColumnValue<String, String> supplierName(String value) => _is.ColumnValue(
    table.supplierName,
    value,
  );

  _is.ColumnValue<String, String> itemsJson(String value) => _is.ColumnValue(
    table.itemsJson,
    value,
  );

  _is.ColumnValue<String, String> summaryText(String value) => _is.ColumnValue(
    table.summaryText,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> approvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.approvedAt,
        value,
      );
}

class RestockDraftTable extends _is.Table<int?> {
  RestockDraftTable({super.tableRelation})
    : super(tableName: 'restock_drafts') {
    updateTable = RestockDraftUpdateTable(this);
    supplierName = _is.ColumnString(
      'supplierName',
      this,
    );
    itemsJson = _is.ColumnString(
      'itemsJson',
      this,
    );
    summaryText = _is.ColumnString(
      'summaryText',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    approvedAt = _is.ColumnDateTime(
      'approvedAt',
      this,
    );
  }

  late final RestockDraftUpdateTable updateTable;

  late final _is.ColumnString supplierName;

  late final _is.ColumnString itemsJson;

  late final _is.ColumnString summaryText;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime approvedAt;

  @override
  List<_is.Column> get columns => [
    id,
    supplierName,
    itemsJson,
    summaryText,
    status,
    createdAt,
    approvedAt,
  ];
}

class RestockDraftInclude extends _is.IncludeObject {
  RestockDraftInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RestockDraft.t;
}

class RestockDraftIncludeList extends _is.IncludeList {
  RestockDraftIncludeList._({
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RestockDraft.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RestockDraft.t;
}

class RestockDraftRepository {
  const RestockDraftRepository._();

  /// Returns a list of [RestockDraft]s matching the given query parameters.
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
  Future<List<RestockDraft>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RestockDraft>(
      where: where?.call(RestockDraft.t),
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RestockDraft]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RestockDraft.t`.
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
  _ida.Stream<List<RestockDraft>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RestockDraft>(
      where: where?.call(RestockDraft.t),
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RestockDraft] matching the given query parameters.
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
  Future<RestockDraft?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    int? offset,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RestockDraft>(
      where: where?.call(RestockDraft.t),
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RestockDraft] by its [id] or null if no such row exists.
  Future<RestockDraft?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RestockDraft>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RestockDraft]s in the list and returns the inserted rows.
  ///
  /// The returned [RestockDraft]s will have their `id` fields set.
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
  Future<List<RestockDraft>> insert(
    _is.DatabaseSession session,
    List<RestockDraft> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RestockDraft>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RestockDraft] and returns the inserted row.
  ///
  /// The returned [RestockDraft] will have its `id` field set.
  Future<RestockDraft> insertRow(
    _is.DatabaseSession session,
    RestockDraft row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RestockDraft>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RestockDraft]s in the list and returns the resulting rows.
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
  /// The returned [RestockDraft]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RestockDraft>> upsert(
    _is.DatabaseSession session,
    List<RestockDraft> rows, {
    required _is.ColumnSelections<RestockDraftTable> conflictColumns,
    _is.ColumnSelections<RestockDraftTable>? updateColumns,
    _is.WhereExpressionBuilder<RestockDraftTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RestockDraft>(
      rows,
      conflictColumns: conflictColumns(RestockDraft.t),
      updateColumns: updateColumns?.call(RestockDraft.t),
      updateWhere: updateWhere?.call(RestockDraft.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RestockDraft] and returns the resulting row.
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
  /// The returned [RestockDraft] will have its `id` field set.
  Future<RestockDraft?> upsertRow(
    _is.DatabaseSession session,
    RestockDraft row, {
    required _is.ColumnSelections<RestockDraftTable> conflictColumns,
    _is.ColumnSelections<RestockDraftTable>? updateColumns,
    _is.WhereExpressionBuilder<RestockDraftTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RestockDraft>(
      row,
      conflictColumns: conflictColumns(RestockDraft.t),
      updateColumns: updateColumns?.call(RestockDraft.t),
      updateWhere: updateWhere?.call(RestockDraft.t),
      transaction: transaction,
    );
  }

  /// Updates all [RestockDraft]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RestockDraft>> update(
    _is.DatabaseSession session,
    List<RestockDraft> rows, {
    _is.ColumnSelections<RestockDraftTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RestockDraft>(
      rows,
      columns: columns?.call(RestockDraft.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RestockDraft]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RestockDraft> updateRow(
    _is.DatabaseSession session,
    RestockDraft row, {
    _is.ColumnSelections<RestockDraftTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RestockDraft>(
      row,
      columns: columns?.call(RestockDraft.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RestockDraft] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RestockDraft?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RestockDraftUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RestockDraft>(
      id,
      columnValues: columnValues(RestockDraft.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RestockDraft]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RestockDraft>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RestockDraftUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RestockDraftTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RestockDraft>(
      columnValues: columnValues(RestockDraft.t.updateTable),
      where: where(RestockDraft.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RestockDraft]s in the list and returns the deleted rows.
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
  Future<List<RestockDraft>> delete(
    _is.DatabaseSession session,
    List<RestockDraft> rows, {
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RestockDraft>(
      rows,
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RestockDraft].
  Future<RestockDraft> deleteRow(
    _is.DatabaseSession session,
    RestockDraft row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RestockDraft>(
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
  Future<List<RestockDraft>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RestockDraftTable> where,
    _is.OrderByBuilder<RestockDraftTable>? orderBy,
    _is.OrderByListBuilder<RestockDraftTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RestockDraft>(
      where: where(RestockDraft.t),
      orderBy: orderBy?.call(RestockDraft.t),
      orderByList: orderByList?.call(RestockDraft.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RestockDraftTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RestockDraft>(
      where: where?.call(RestockDraft.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RestockDraft] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RestockDraftTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RestockDraft>(
      where: where(RestockDraft.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
