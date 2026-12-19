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

abstract class SosAlert
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SosAlert._({
    this.id,
    required this.userId,
    required this.message,
    this.latitude,
    this.longitude,
    this.mapsUrl,
    required this.createdAt,
  });

  factory SosAlert({
    int? id,
    required String userId,
    required String message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    required DateTime createdAt,
  }) = _SosAlertImpl;

  factory SosAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return SosAlert(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      message: jsonSerialization['message'] as String,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      mapsUrl: jsonSerialization['mapsUrl'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = SosAlertTable();

  static const db = SosAlertRepository._();

  @override
  int? id;

  String userId;

  String message;

  double? latitude;

  double? longitude;

  String? mapsUrl;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SosAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SosAlert copyWith({
    int? id,
    String? userId,
    String? message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SosAlert',
      if (id != null) 'id': id,
      'userId': userId,
      'message': message,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapsUrl != null) 'mapsUrl': mapsUrl,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SosAlert',
      if (id != null) 'id': id,
      'userId': userId,
      'message': message,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapsUrl != null) 'mapsUrl': mapsUrl,
      'createdAt': createdAt.toJson(),
    };
  }

  static SosAlertInclude include() {
    return SosAlertInclude._();
  }

  static SosAlertIncludeList includeList({
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    SosAlertInclude? include,
  }) {
    return SosAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SosAlertImpl extends SosAlert {
  _SosAlertImpl({
    int? id,
    required String userId,
    required String message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    required DateTime createdAt,
  }) : super._(
         id: id,
         userId: userId,
         message: message,
         latitude: latitude,
         longitude: longitude,
         mapsUrl: mapsUrl,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SosAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SosAlert copyWith({
    Object? id = _Undefined,
    String? userId,
    String? message,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    Object? mapsUrl = _Undefined,
    DateTime? createdAt,
  }) {
    return SosAlert(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      mapsUrl: mapsUrl is String? ? mapsUrl : this.mapsUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SosAlertUpdateTable extends _is.UpdateTable<SosAlertTable> {
  SosAlertUpdateTable(super.table);

  _is.ColumnValue<String, String> userId(String value) => _is.ColumnValue(
    table.userId,
    value,
  );

  _is.ColumnValue<String, String> message(String value) => _is.ColumnValue(
    table.message,
    value,
  );

  _is.ColumnValue<double, double> latitude(double? value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double? value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<String, String> mapsUrl(String? value) => _is.ColumnValue(
    table.mapsUrl,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class SosAlertTable extends _is.Table<int?> {
  SosAlertTable({super.tableRelation}) : super(tableName: 'sos_alert') {
    updateTable = SosAlertUpdateTable(this);
    userId = _is.ColumnString(
      'userId',
      this,
    );
    message = _is.ColumnString(
      'message',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    mapsUrl = _is.ColumnString(
      'mapsUrl',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final SosAlertUpdateTable updateTable;

  late final _is.ColumnString userId;

  late final _is.ColumnString message;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnString mapsUrl;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    message,
    latitude,
    longitude,
    mapsUrl,
    createdAt,
  ];
}

class SosAlertInclude extends _is.IncludeObject {
  SosAlertInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SosAlert.t;
}

class SosAlertIncludeList extends _is.IncludeList {
  SosAlertIncludeList._({
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SosAlert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SosAlert.t;
}

class SosAlertRepository {
  const SosAlertRepository._();

  /// Returns a list of [SosAlert]s matching the given query parameters.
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
  Future<List<SosAlert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SosAlert>(
      where: where?.call(SosAlert.t),
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SosAlert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SosAlert.t`.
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
  _ida.Stream<List<SosAlert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SosAlert>(
      where: where?.call(SosAlert.t),
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SosAlert] matching the given query parameters.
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
  Future<SosAlert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    int? offset,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SosAlert>(
      where: where?.call(SosAlert.t),
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SosAlert] by its [id] or null if no such row exists.
  Future<SosAlert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SosAlert>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SosAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [SosAlert]s will have their `id` fields set.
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
  Future<List<SosAlert>> insert(
    _is.DatabaseSession session,
    List<SosAlert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SosAlert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SosAlert] and returns the inserted row.
  ///
  /// The returned [SosAlert] will have its `id` field set.
  Future<SosAlert> insertRow(
    _is.DatabaseSession session,
    SosAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SosAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SosAlert]s in the list and returns the resulting rows.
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
  /// The returned [SosAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosAlert>> upsert(
    _is.DatabaseSession session,
    List<SosAlert> rows, {
    required _is.ColumnSelections<SosAlertTable> conflictColumns,
    _is.ColumnSelections<SosAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<SosAlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SosAlert>(
      rows,
      conflictColumns: conflictColumns(SosAlert.t),
      updateColumns: updateColumns?.call(SosAlert.t),
      updateWhere: updateWhere?.call(SosAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SosAlert] and returns the resulting row.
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
  /// The returned [SosAlert] will have its `id` field set.
  Future<SosAlert?> upsertRow(
    _is.DatabaseSession session,
    SosAlert row, {
    required _is.ColumnSelections<SosAlertTable> conflictColumns,
    _is.ColumnSelections<SosAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<SosAlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SosAlert>(
      row,
      conflictColumns: conflictColumns(SosAlert.t),
      updateColumns: updateColumns?.call(SosAlert.t),
      updateWhere: updateWhere?.call(SosAlert.t),
      transaction: transaction,
    );
  }

  /// Updates all [SosAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosAlert>> update(
    _is.DatabaseSession session,
    List<SosAlert> rows, {
    _is.ColumnSelections<SosAlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SosAlert>(
      rows,
      columns: columns?.call(SosAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SosAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SosAlert> updateRow(
    _is.DatabaseSession session,
    SosAlert row, {
    _is.ColumnSelections<SosAlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SosAlert>(
      row,
      columns: columns?.call(SosAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SosAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SosAlert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SosAlertUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SosAlert>(
      id,
      columnValues: columnValues(SosAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SosAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosAlert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SosAlertUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SosAlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SosAlert>(
      columnValues: columnValues(SosAlert.t.updateTable),
      where: where(SosAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SosAlert]s in the list and returns the deleted rows.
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
  Future<List<SosAlert>> delete(
    _is.DatabaseSession session,
    List<SosAlert> rows, {
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SosAlert>(
      rows,
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SosAlert].
  Future<SosAlert> deleteRow(
    _is.DatabaseSession session,
    SosAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SosAlert>(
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
  Future<List<SosAlert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SosAlertTable> where,
    _is.OrderByBuilder<SosAlertTable>? orderBy,
    _is.OrderByListBuilder<SosAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SosAlert>(
      where: where(SosAlert.t),
      orderBy: orderBy?.call(SosAlert.t),
      orderByList: orderByList?.call(SosAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosAlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SosAlert>(
      where: where?.call(SosAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SosAlert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SosAlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SosAlert>(
      where: where(SosAlert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
