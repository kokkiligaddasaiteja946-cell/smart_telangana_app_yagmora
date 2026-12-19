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

abstract class FavouritePlace
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  FavouritePlace._({
    this.id,
    required this.userId,
    required this.placeName,
    required this.savedAt,
  });

  factory FavouritePlace({
    int? id,
    required String userId,
    required String placeName,
    required DateTime savedAt,
  }) = _FavouritePlaceImpl;

  factory FavouritePlace.fromJson(Map<String, dynamic> jsonSerialization) {
    return FavouritePlace(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      placeName: jsonSerialization['placeName'] as String,
      savedAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['savedAt']),
    );
  }

  static final t = FavouritePlaceTable();

  static const db = FavouritePlaceRepository._();

  @override
  int? id;

  String userId;

  String placeName;

  DateTime savedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [FavouritePlace]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FavouritePlace copyWith({
    int? id,
    String? userId,
    String? placeName,
    DateTime? savedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FavouritePlace',
      if (id != null) 'id': id,
      'userId': userId,
      'placeName': placeName,
      'savedAt': savedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FavouritePlace',
      if (id != null) 'id': id,
      'userId': userId,
      'placeName': placeName,
      'savedAt': savedAt.toJson(),
    };
  }

  static FavouritePlaceInclude include() {
    return FavouritePlaceInclude._();
  }

  static FavouritePlaceIncludeList includeList({
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    FavouritePlaceInclude? include,
  }) {
    return FavouritePlaceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FavouritePlaceImpl extends FavouritePlace {
  _FavouritePlaceImpl({
    int? id,
    required String userId,
    required String placeName,
    required DateTime savedAt,
  }) : super._(
         id: id,
         userId: userId,
         placeName: placeName,
         savedAt: savedAt,
       );

  /// Returns a shallow copy of this [FavouritePlace]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FavouritePlace copyWith({
    Object? id = _Undefined,
    String? userId,
    String? placeName,
    DateTime? savedAt,
  }) {
    return FavouritePlace(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      placeName: placeName ?? this.placeName,
      savedAt: savedAt ?? this.savedAt,
    );
  }
}

class FavouritePlaceUpdateTable extends _is.UpdateTable<FavouritePlaceTable> {
  FavouritePlaceUpdateTable(super.table);

  _is.ColumnValue<String, String> userId(String value) => _is.ColumnValue(
    table.userId,
    value,
  );

  _is.ColumnValue<String, String> placeName(String value) => _is.ColumnValue(
    table.placeName,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> savedAt(DateTime value) =>
      _is.ColumnValue(
        table.savedAt,
        value,
      );
}

class FavouritePlaceTable extends _is.Table<int?> {
  FavouritePlaceTable({super.tableRelation})
    : super(tableName: 'favourite_place') {
    updateTable = FavouritePlaceUpdateTable(this);
    userId = _is.ColumnString(
      'userId',
      this,
    );
    placeName = _is.ColumnString(
      'placeName',
      this,
    );
    savedAt = _is.ColumnDateTime(
      'savedAt',
      this,
    );
  }

  late final FavouritePlaceUpdateTable updateTable;

  late final _is.ColumnString userId;

  late final _is.ColumnString placeName;

  late final _is.ColumnDateTime savedAt;

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    placeName,
    savedAt,
  ];
}

class FavouritePlaceInclude extends _is.IncludeObject {
  FavouritePlaceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => FavouritePlace.t;
}

class FavouritePlaceIncludeList extends _is.IncludeList {
  FavouritePlaceIncludeList._({
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FavouritePlace.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => FavouritePlace.t;
}

class FavouritePlaceRepository {
  const FavouritePlaceRepository._();

  /// Returns a list of [FavouritePlace]s matching the given query parameters.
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
  Future<List<FavouritePlace>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FavouritePlace>(
      where: where?.call(FavouritePlace.t),
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FavouritePlace]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FavouritePlace.t`.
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
  _ida.Stream<List<FavouritePlace>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FavouritePlace>(
      where: where?.call(FavouritePlace.t),
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FavouritePlace] matching the given query parameters.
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
  Future<FavouritePlace?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    int? offset,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FavouritePlace>(
      where: where?.call(FavouritePlace.t),
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FavouritePlace] by its [id] or null if no such row exists.
  Future<FavouritePlace?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FavouritePlace>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FavouritePlace]s in the list and returns the inserted rows.
  ///
  /// The returned [FavouritePlace]s will have their `id` fields set.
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
  Future<List<FavouritePlace>> insert(
    _is.DatabaseSession session,
    List<FavouritePlace> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FavouritePlace>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FavouritePlace] and returns the inserted row.
  ///
  /// The returned [FavouritePlace] will have its `id` field set.
  Future<FavouritePlace> insertRow(
    _is.DatabaseSession session,
    FavouritePlace row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FavouritePlace>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FavouritePlace]s in the list and returns the resulting rows.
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
  /// The returned [FavouritePlace]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FavouritePlace>> upsert(
    _is.DatabaseSession session,
    List<FavouritePlace> rows, {
    required _is.ColumnSelections<FavouritePlaceTable> conflictColumns,
    _is.ColumnSelections<FavouritePlaceTable>? updateColumns,
    _is.WhereExpressionBuilder<FavouritePlaceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FavouritePlace>(
      rows,
      conflictColumns: conflictColumns(FavouritePlace.t),
      updateColumns: updateColumns?.call(FavouritePlace.t),
      updateWhere: updateWhere?.call(FavouritePlace.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FavouritePlace] and returns the resulting row.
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
  /// The returned [FavouritePlace] will have its `id` field set.
  Future<FavouritePlace?> upsertRow(
    _is.DatabaseSession session,
    FavouritePlace row, {
    required _is.ColumnSelections<FavouritePlaceTable> conflictColumns,
    _is.ColumnSelections<FavouritePlaceTable>? updateColumns,
    _is.WhereExpressionBuilder<FavouritePlaceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FavouritePlace>(
      row,
      conflictColumns: conflictColumns(FavouritePlace.t),
      updateColumns: updateColumns?.call(FavouritePlace.t),
      updateWhere: updateWhere?.call(FavouritePlace.t),
      transaction: transaction,
    );
  }

  /// Updates all [FavouritePlace]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FavouritePlace>> update(
    _is.DatabaseSession session,
    List<FavouritePlace> rows, {
    _is.ColumnSelections<FavouritePlaceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FavouritePlace>(
      rows,
      columns: columns?.call(FavouritePlace.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FavouritePlace]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FavouritePlace> updateRow(
    _is.DatabaseSession session,
    FavouritePlace row, {
    _is.ColumnSelections<FavouritePlaceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FavouritePlace>(
      row,
      columns: columns?.call(FavouritePlace.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FavouritePlace] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FavouritePlace?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<FavouritePlaceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FavouritePlace>(
      id,
      columnValues: columnValues(FavouritePlace.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FavouritePlace]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FavouritePlace>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FavouritePlaceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<FavouritePlaceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FavouritePlace>(
      columnValues: columnValues(FavouritePlace.t.updateTable),
      where: where(FavouritePlace.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FavouritePlace]s in the list and returns the deleted rows.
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
  Future<List<FavouritePlace>> delete(
    _is.DatabaseSession session,
    List<FavouritePlace> rows, {
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FavouritePlace>(
      rows,
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FavouritePlace].
  Future<FavouritePlace> deleteRow(
    _is.DatabaseSession session,
    FavouritePlace row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FavouritePlace>(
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
  Future<List<FavouritePlace>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FavouritePlaceTable> where,
    _is.OrderByBuilder<FavouritePlaceTable>? orderBy,
    _is.OrderByListBuilder<FavouritePlaceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FavouritePlace>(
      where: where(FavouritePlace.t),
      orderBy: orderBy?.call(FavouritePlace.t),
      orderByList: orderByList?.call(FavouritePlace.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FavouritePlaceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FavouritePlace>(
      where: where?.call(FavouritePlace.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FavouritePlace] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FavouritePlaceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FavouritePlace>(
      where: where(FavouritePlace.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
