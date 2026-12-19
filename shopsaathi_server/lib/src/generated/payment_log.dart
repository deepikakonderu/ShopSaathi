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

abstract class PaymentLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PaymentLog._({
    this.id,
    required this.customerId,
    required this.customerName,
    required this.amountPaid,
    required this.paymentMode,
    required this.createdAt,
  });

  factory PaymentLog({
    int? id,
    required int customerId,
    required String customerName,
    required double amountPaid,
    required String paymentMode,
    required DateTime createdAt,
  }) = _PaymentLogImpl;

  factory PaymentLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaymentLog(
      id: jsonSerialization['id'] as int?,
      customerId: jsonSerialization['customerId'] as int,
      customerName: jsonSerialization['customerName'] as String,
      amountPaid: (jsonSerialization['amountPaid'] as num).toDouble(),
      paymentMode: jsonSerialization['paymentMode'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = PaymentLogTable();

  static const db = PaymentLogRepository._();

  @override
  int? id;

  int customerId;

  String customerName;

  double amountPaid;

  String paymentMode;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaymentLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PaymentLog copyWith({
    int? id,
    int? customerId,
    String? customerName,
    double? amountPaid,
    String? paymentMode,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaymentLog',
      if (id != null) 'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'amountPaid': amountPaid,
      'paymentMode': paymentMode,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaymentLog',
      if (id != null) 'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'amountPaid': amountPaid,
      'paymentMode': paymentMode,
      'createdAt': createdAt.toJson(),
    };
  }

  static PaymentLogInclude include() {
    return PaymentLogInclude._();
  }

  static PaymentLogIncludeList includeList({
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    PaymentLogInclude? include,
  }) {
    return PaymentLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaymentLogImpl extends PaymentLog {
  _PaymentLogImpl({
    int? id,
    required int customerId,
    required String customerName,
    required double amountPaid,
    required String paymentMode,
    required DateTime createdAt,
  }) : super._(
         id: id,
         customerId: customerId,
         customerName: customerName,
         amountPaid: amountPaid,
         paymentMode: paymentMode,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PaymentLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PaymentLog copyWith({
    Object? id = _Undefined,
    int? customerId,
    String? customerName,
    double? amountPaid,
    String? paymentMode,
    DateTime? createdAt,
  }) {
    return PaymentLog(
      id: id is int? ? id : this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentMode: paymentMode ?? this.paymentMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class PaymentLogUpdateTable extends _is.UpdateTable<PaymentLogTable> {
  PaymentLogUpdateTable(super.table);

  _is.ColumnValue<int, int> customerId(int value) => _is.ColumnValue(
    table.customerId,
    value,
  );

  _is.ColumnValue<String, String> customerName(String value) => _is.ColumnValue(
    table.customerName,
    value,
  );

  _is.ColumnValue<double, double> amountPaid(double value) => _is.ColumnValue(
    table.amountPaid,
    value,
  );

  _is.ColumnValue<String, String> paymentMode(String value) => _is.ColumnValue(
    table.paymentMode,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class PaymentLogTable extends _is.Table<int?> {
  PaymentLogTable({super.tableRelation}) : super(tableName: 'payment_logs') {
    updateTable = PaymentLogUpdateTable(this);
    customerId = _is.ColumnInt(
      'customerId',
      this,
    );
    customerName = _is.ColumnString(
      'customerName',
      this,
    );
    amountPaid = _is.ColumnDouble(
      'amountPaid',
      this,
    );
    paymentMode = _is.ColumnString(
      'paymentMode',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final PaymentLogUpdateTable updateTable;

  late final _is.ColumnInt customerId;

  late final _is.ColumnString customerName;

  late final _is.ColumnDouble amountPaid;

  late final _is.ColumnString paymentMode;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    customerId,
    customerName,
    amountPaid,
    paymentMode,
    createdAt,
  ];
}

class PaymentLogInclude extends _is.IncludeObject {
  PaymentLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaymentLog.t;
}

class PaymentLogIncludeList extends _is.IncludeList {
  PaymentLogIncludeList._({
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaymentLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaymentLog.t;
}

class PaymentLogRepository {
  const PaymentLogRepository._();

  /// Returns a list of [PaymentLog]s matching the given query parameters.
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
  Future<List<PaymentLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaymentLog>(
      where: where?.call(PaymentLog.t),
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaymentLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaymentLog.t`.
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
  _ida.Stream<List<PaymentLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaymentLog>(
      where: where?.call(PaymentLog.t),
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaymentLog] matching the given query parameters.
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
  Future<PaymentLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    int? offset,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaymentLog>(
      where: where?.call(PaymentLog.t),
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaymentLog] by its [id] or null if no such row exists.
  Future<PaymentLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaymentLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaymentLog]s in the list and returns the inserted rows.
  ///
  /// The returned [PaymentLog]s will have their `id` fields set.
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
  Future<List<PaymentLog>> insert(
    _is.DatabaseSession session,
    List<PaymentLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaymentLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaymentLog] and returns the inserted row.
  ///
  /// The returned [PaymentLog] will have its `id` field set.
  Future<PaymentLog> insertRow(
    _is.DatabaseSession session,
    PaymentLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaymentLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaymentLog]s in the list and returns the resulting rows.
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
  /// The returned [PaymentLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaymentLog>> upsert(
    _is.DatabaseSession session,
    List<PaymentLog> rows, {
    required _is.ColumnSelections<PaymentLogTable> conflictColumns,
    _is.ColumnSelections<PaymentLogTable>? updateColumns,
    _is.WhereExpressionBuilder<PaymentLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaymentLog>(
      rows,
      conflictColumns: conflictColumns(PaymentLog.t),
      updateColumns: updateColumns?.call(PaymentLog.t),
      updateWhere: updateWhere?.call(PaymentLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaymentLog] and returns the resulting row.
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
  /// The returned [PaymentLog] will have its `id` field set.
  Future<PaymentLog?> upsertRow(
    _is.DatabaseSession session,
    PaymentLog row, {
    required _is.ColumnSelections<PaymentLogTable> conflictColumns,
    _is.ColumnSelections<PaymentLogTable>? updateColumns,
    _is.WhereExpressionBuilder<PaymentLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaymentLog>(
      row,
      conflictColumns: conflictColumns(PaymentLog.t),
      updateColumns: updateColumns?.call(PaymentLog.t),
      updateWhere: updateWhere?.call(PaymentLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaymentLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaymentLog>> update(
    _is.DatabaseSession session,
    List<PaymentLog> rows, {
    _is.ColumnSelections<PaymentLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaymentLog>(
      rows,
      columns: columns?.call(PaymentLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaymentLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaymentLog> updateRow(
    _is.DatabaseSession session,
    PaymentLog row, {
    _is.ColumnSelections<PaymentLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaymentLog>(
      row,
      columns: columns?.call(PaymentLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaymentLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaymentLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaymentLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaymentLog>(
      id,
      columnValues: columnValues(PaymentLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaymentLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaymentLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaymentLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PaymentLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaymentLog>(
      columnValues: columnValues(PaymentLog.t.updateTable),
      where: where(PaymentLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaymentLog]s in the list and returns the deleted rows.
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
  Future<List<PaymentLog>> delete(
    _is.DatabaseSession session,
    List<PaymentLog> rows, {
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaymentLog>(
      rows,
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaymentLog].
  Future<PaymentLog> deleteRow(
    _is.DatabaseSession session,
    PaymentLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaymentLog>(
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
  Future<List<PaymentLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaymentLogTable> where,
    _is.OrderByBuilder<PaymentLogTable>? orderBy,
    _is.OrderByListBuilder<PaymentLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaymentLog>(
      where: where(PaymentLog.t),
      orderBy: orderBy?.call(PaymentLog.t),
      orderByList: orderByList?.call(PaymentLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaymentLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaymentLog>(
      where: where?.call(PaymentLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaymentLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaymentLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaymentLog>(
      where: where(PaymentLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
