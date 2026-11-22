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
import 'package:abarrotes_server/src/generated/protocol.dart' as _i1p9jj0z;
import 'package:serverpod/serverpod.dart' as _is;
import '../orders/order.dart' as _ij3i88ow;

/// Una propuesta del costo de envío de un pedido: de la tienda o del
/// cliente. Las del pedido, por fecha, son su historial.
abstract class DeliveryFeeOffer
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  DeliveryFeeOffer._({
    this.id,
    required this.orderId,
    this.order,
    required this.fromCustomer,
    required this.amountCents,
    this.comment,
    this.staffUserId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory DeliveryFeeOffer({
    _is.UuidValue? id,
    required _is.UuidValue orderId,
    _ij3i88ow.Order? order,
    required bool fromCustomer,
    required int amountCents,
    String? comment,
    _is.UuidValue? staffUserId,
    DateTime? createdAt,
  }) = _DeliveryFeeOfferImpl;

  factory DeliveryFeeOffer.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeliveryFeeOffer(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      orderId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['orderId'],
      ),
      order: jsonSerialization['order'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_ij3i88ow.Order>(
              jsonSerialization['order'],
            ),
      fromCustomer: _is.BoolJsonExtension.fromJson(
        jsonSerialization['fromCustomer'],
      ),
      amountCents: jsonSerialization['amountCents'] as int,
      comment: jsonSerialization['comment'] as String?,
      staffUserId: jsonSerialization['staffUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['staffUserId'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = DeliveryFeeOfferTable();

  static const db = DeliveryFeeOfferRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue orderId;

  _ij3i88ow.Order? order;

  /// Del cliente (negociar) o de la tienda (proponer).
  bool fromCustomer;

  int amountCents;

  /// Lo que escribió quien propuso ("Es cerca, a 5 cuadras").
  String? comment;

  /// Quién de la tienda la hizo (null si es del cliente).
  _is.UuidValue? staffUserId;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [DeliveryFeeOffer]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DeliveryFeeOffer copyWith({
    _is.UuidValue? id,
    _is.UuidValue? orderId,
    _ij3i88ow.Order? order,
    bool? fromCustomer,
    int? amountCents,
    String? comment,
    _is.UuidValue? staffUserId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeliveryFeeOffer',
      if (id != null) 'id': id?.toJson(),
      'orderId': orderId.toJson(),
      if (order != null) 'order': order?.toJson(),
      'fromCustomer': fromCustomer,
      'amountCents': amountCents,
      if (comment != null) 'comment': comment,
      if (staffUserId != null) 'staffUserId': staffUserId?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeliveryFeeOffer',
      if (id != null) 'id': id?.toJson(),
      'orderId': orderId.toJson(),
      if (order != null) 'order': order?.toJsonForProtocol(),
      'fromCustomer': fromCustomer,
      'amountCents': amountCents,
      if (comment != null) 'comment': comment,
      if (staffUserId != null) 'staffUserId': staffUserId?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static DeliveryFeeOfferInclude include({_ij3i88ow.OrderInclude? order}) {
    return DeliveryFeeOfferInclude._(order: order);
  }

  static DeliveryFeeOfferIncludeList includeList({
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    DeliveryFeeOfferInclude? include,
  }) {
    return DeliveryFeeOfferIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeliveryFeeOfferImpl extends DeliveryFeeOffer {
  _DeliveryFeeOfferImpl({
    _is.UuidValue? id,
    required _is.UuidValue orderId,
    _ij3i88ow.Order? order,
    required bool fromCustomer,
    required int amountCents,
    String? comment,
    _is.UuidValue? staffUserId,
    DateTime? createdAt,
  }) : super._(
         id: id,
         orderId: orderId,
         order: order,
         fromCustomer: fromCustomer,
         amountCents: amountCents,
         comment: comment,
         staffUserId: staffUserId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [DeliveryFeeOffer]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DeliveryFeeOffer copyWith({
    Object? id = _Undefined,
    _is.UuidValue? orderId,
    Object? order = _Undefined,
    bool? fromCustomer,
    int? amountCents,
    Object? comment = _Undefined,
    Object? staffUserId = _Undefined,
    DateTime? createdAt,
  }) {
    return DeliveryFeeOffer(
      id: id is _is.UuidValue? ? id : this.id,
      orderId: orderId ?? this.orderId,
      order: order is _ij3i88ow.Order? ? order : this.order?.copyWith(),
      fromCustomer: fromCustomer ?? this.fromCustomer,
      amountCents: amountCents ?? this.amountCents,
      comment: comment is String? ? comment : this.comment,
      staffUserId: staffUserId is _is.UuidValue?
          ? staffUserId
          : this.staffUserId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DeliveryFeeOfferUpdateTable
    extends _is.UpdateTable<DeliveryFeeOfferTable> {
  DeliveryFeeOfferUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> orderId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.orderId,
        value,
      );

  _is.ColumnValue<bool, bool> fromCustomer(bool value) => _is.ColumnValue(
    table.fromCustomer,
    value,
  );

  _is.ColumnValue<int, int> amountCents(int value) => _is.ColumnValue(
    table.amountCents,
    value,
  );

  _is.ColumnValue<String, String> comment(String? value) => _is.ColumnValue(
    table.comment,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> staffUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.staffUserId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class DeliveryFeeOfferTable extends _is.Table<_is.UuidValue?> {
  DeliveryFeeOfferTable({super.tableRelation})
    : super(tableName: 'delivery_fee_offers') {
    updateTable = DeliveryFeeOfferUpdateTable(this);
    orderId = _is.ColumnUuid(
      'orderId',
      this,
    );
    fromCustomer = _is.ColumnBool(
      'fromCustomer',
      this,
    );
    amountCents = _is.ColumnInt(
      'amountCents',
      this,
    );
    comment = _is.ColumnString(
      'comment',
      this,
    );
    staffUserId = _is.ColumnUuid(
      'staffUserId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final DeliveryFeeOfferUpdateTable updateTable;

  late final _is.ColumnUuid orderId;

  _ij3i88ow.OrderTable? _order;

  /// Del cliente (negociar) o de la tienda (proponer).
  late final _is.ColumnBool fromCustomer;

  late final _is.ColumnInt amountCents;

  /// Lo que escribió quien propuso ("Es cerca, a 5 cuadras").
  late final _is.ColumnString comment;

  /// Quién de la tienda la hizo (null si es del cliente).
  late final _is.ColumnUuid staffUserId;

  late final _is.ColumnDateTime createdAt;

  _ij3i88ow.OrderTable get order {
    if (_order != null) return _order!;
    _order = _is.createRelationTable(
      relationFieldName: 'order',
      field: DeliveryFeeOffer.t.orderId,
      foreignField: _ij3i88ow.Order.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ij3i88ow.OrderTable(tableRelation: foreignTableRelation),
    );
    return _order!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    orderId,
    fromCustomer,
    amountCents,
    comment,
    staffUserId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'order') {
      return order;
    }
    return null;
  }
}

class DeliveryFeeOfferInclude extends _is.IncludeObject {
  DeliveryFeeOfferInclude._({_ij3i88ow.OrderInclude? order}) {
    _order = order;
  }

  _ij3i88ow.OrderInclude? _order;

  @override
  Map<String, _is.Include?> get includes => {'order': _order};

  @override
  _is.Table<_is.UuidValue?> get table => DeliveryFeeOffer.t;
}

class DeliveryFeeOfferIncludeList extends _is.IncludeList {
  DeliveryFeeOfferIncludeList._({
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DeliveryFeeOffer.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => DeliveryFeeOffer.t;
}

class DeliveryFeeOfferRepository {
  const DeliveryFeeOfferRepository._();

  final attachRow = const DeliveryFeeOfferAttachRowRepository._();

  /// Returns a list of [DeliveryFeeOffer]s matching the given query parameters.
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
  Future<List<DeliveryFeeOffer>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    _is.Transaction? transaction,
    DeliveryFeeOfferInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DeliveryFeeOffer>(
      where: where?.call(DeliveryFeeOffer.t),
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [DeliveryFeeOffer] matching the given query parameters.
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
  Future<DeliveryFeeOffer?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? where,
    int? offset,
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    _is.Transaction? transaction,
    DeliveryFeeOfferInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DeliveryFeeOffer>(
      where: where?.call(DeliveryFeeOffer.t),
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DeliveryFeeOffer] by its [id] or null if no such row exists.
  Future<DeliveryFeeOffer?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    DeliveryFeeOfferInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DeliveryFeeOffer>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DeliveryFeeOffer]s in the list and returns the inserted rows.
  ///
  /// The returned [DeliveryFeeOffer]s will have their `id` fields set.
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
  Future<List<DeliveryFeeOffer>> insert(
    _is.DatabaseSession session,
    List<DeliveryFeeOffer> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DeliveryFeeOffer>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DeliveryFeeOffer] and returns the inserted row.
  ///
  /// The returned [DeliveryFeeOffer] will have its `id` field set.
  Future<DeliveryFeeOffer> insertRow(
    _is.DatabaseSession session,
    DeliveryFeeOffer row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DeliveryFeeOffer>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DeliveryFeeOffer]s in the list and returns the resulting rows.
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
  /// The returned [DeliveryFeeOffer]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DeliveryFeeOffer>> upsert(
    _is.DatabaseSession session,
    List<DeliveryFeeOffer> rows, {
    required _is.ColumnSelections<DeliveryFeeOfferTable> conflictColumns,
    _is.ColumnSelections<DeliveryFeeOfferTable>? updateColumns,
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DeliveryFeeOffer>(
      rows,
      conflictColumns: conflictColumns(DeliveryFeeOffer.t),
      updateColumns: updateColumns?.call(DeliveryFeeOffer.t),
      updateWhere: updateWhere?.call(DeliveryFeeOffer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DeliveryFeeOffer] and returns the resulting row.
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
  /// The returned [DeliveryFeeOffer] will have its `id` field set.
  Future<DeliveryFeeOffer?> upsertRow(
    _is.DatabaseSession session,
    DeliveryFeeOffer row, {
    required _is.ColumnSelections<DeliveryFeeOfferTable> conflictColumns,
    _is.ColumnSelections<DeliveryFeeOfferTable>? updateColumns,
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DeliveryFeeOffer>(
      row,
      conflictColumns: conflictColumns(DeliveryFeeOffer.t),
      updateColumns: updateColumns?.call(DeliveryFeeOffer.t),
      updateWhere: updateWhere?.call(DeliveryFeeOffer.t),
      transaction: transaction,
    );
  }

  /// Updates all [DeliveryFeeOffer]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DeliveryFeeOffer>> update(
    _is.DatabaseSession session,
    List<DeliveryFeeOffer> rows, {
    _is.ColumnSelections<DeliveryFeeOfferTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DeliveryFeeOffer>(
      rows,
      columns: columns?.call(DeliveryFeeOffer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DeliveryFeeOffer]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DeliveryFeeOffer> updateRow(
    _is.DatabaseSession session,
    DeliveryFeeOffer row, {
    _is.ColumnSelections<DeliveryFeeOfferTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DeliveryFeeOffer>(
      row,
      columns: columns?.call(DeliveryFeeOffer.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DeliveryFeeOffer] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DeliveryFeeOffer?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<DeliveryFeeOfferUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DeliveryFeeOffer>(
      id,
      columnValues: columnValues(DeliveryFeeOffer.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DeliveryFeeOffer]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DeliveryFeeOffer>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DeliveryFeeOfferUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<DeliveryFeeOfferTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DeliveryFeeOffer>(
      columnValues: columnValues(DeliveryFeeOffer.t.updateTable),
      where: where(DeliveryFeeOffer.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DeliveryFeeOffer]s in the list and returns the deleted rows.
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
  Future<List<DeliveryFeeOffer>> delete(
    _is.DatabaseSession session,
    List<DeliveryFeeOffer> rows, {
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DeliveryFeeOffer>(
      rows,
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DeliveryFeeOffer].
  Future<DeliveryFeeOffer> deleteRow(
    _is.DatabaseSession session,
    DeliveryFeeOffer row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DeliveryFeeOffer>(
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
  Future<List<DeliveryFeeOffer>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DeliveryFeeOfferTable> where,
    _is.OrderByBuilder<DeliveryFeeOfferTable>? orderBy,
    _is.OrderByListBuilder<DeliveryFeeOfferTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DeliveryFeeOffer>(
      where: where(DeliveryFeeOffer.t),
      orderBy: orderBy?.call(DeliveryFeeOffer.t),
      orderByList: orderByList?.call(DeliveryFeeOffer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DeliveryFeeOfferTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DeliveryFeeOffer>(
      where: where?.call(DeliveryFeeOffer.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DeliveryFeeOffer] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DeliveryFeeOfferTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DeliveryFeeOffer>(
      where: where(DeliveryFeeOffer.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class DeliveryFeeOfferAttachRowRepository {
  const DeliveryFeeOfferAttachRowRepository._();

  /// Creates a relation between the given [DeliveryFeeOffer] and [Order]
  /// by setting the [DeliveryFeeOffer]'s foreign key `orderId` to refer to the [Order].
  Future<void> order(
    _is.DatabaseSession session,
    DeliveryFeeOffer deliveryFeeOffer,
    _ij3i88ow.Order order, {
    _is.Transaction? transaction,
  }) async {
    if (deliveryFeeOffer.id == null) {
      throw ArgumentError.notNull('deliveryFeeOffer.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $deliveryFeeOffer = deliveryFeeOffer.copyWith(orderId: order.id);
    await session.db.updateRow<DeliveryFeeOffer>(
      $deliveryFeeOffer,
      columns: [DeliveryFeeOffer.t.orderId],
      transaction: transaction,
    );
  }
}
