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
import '../users/user.dart' as _iqzoui01;

/// Los puntos de un cliente: su saldo (lo que suman sus movimientos), su
/// última actividad (para el vencimiento) y su código para invitar. Se crea
/// la primera vez que hace falta (RewardLedger.account).
abstract class RewardAccount
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardAccount._({
    this.id,
    required this.userId,
    this.user,
    int? balance,
    required this.lastActivityAt,
    required this.referralCode,
    this.referredByUserId,
    this.referredBy,
    DateTime? createdAt,
  }) : balance = balance ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory RewardAccount({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    int? balance,
    required DateTime lastActivityAt,
    required String referralCode,
    _is.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  }) = _RewardAccountImpl;

  factory RewardAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardAccount(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      balance: jsonSerialization['balance'] as int?,
      lastActivityAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastActivityAt'],
      ),
      referralCode: jsonSerialization['referralCode'] as String,
      referredByUserId: jsonSerialization['referredByUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['referredByUserId'],
            ),
      referredBy: jsonSerialization['referredBy'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['referredBy'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RewardAccountTable();

  static const db = RewardAccountRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue userId;

  _iqzoui01.User? user;

  int balance;

  /// El último movimiento que no fue un vencimiento.
  DateTime lastActivityAt;

  /// 8 caracteres sin 0/O/1/I: lo comparte para invitar.
  String referralCode;

  /// Quién lo invitó: se elige una vez, antes de su primer pedido.
  _is.UuidValue? referredByUserId;

  _iqzoui01.User? referredBy;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardAccount]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardAccount copyWith({
    _is.UuidValue? id,
    _is.UuidValue? userId,
    _iqzoui01.User? user,
    int? balance,
    DateTime? lastActivityAt,
    String? referralCode,
    _is.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardAccount',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'balance': balance,
      'lastActivityAt': lastActivityAt.toJson(),
      'referralCode': referralCode,
      if (referredByUserId != null)
        'referredByUserId': referredByUserId?.toJson(),
      if (referredBy != null) 'referredBy': referredBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardAccount',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'balance': balance,
      'lastActivityAt': lastActivityAt.toJson(),
      'referralCode': referralCode,
      if (referredByUserId != null)
        'referredByUserId': referredByUserId?.toJson(),
      if (referredBy != null) 'referredBy': referredBy?.toJsonForProtocol(),
      'createdAt': createdAt.toJson(),
    };
  }

  static RewardAccountInclude include({
    _iqzoui01.UserInclude? user,
    _iqzoui01.UserInclude? referredBy,
  }) {
    return RewardAccountInclude._(
      user: user,
      referredBy: referredBy,
    );
  }

  static RewardAccountIncludeList includeList({
    _is.WhereExpressionBuilder<RewardAccountTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    RewardAccountInclude? include,
  }) {
    return RewardAccountIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardAccountImpl extends RewardAccount {
  _RewardAccountImpl({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    int? balance,
    required DateTime lastActivityAt,
    required String referralCode,
    _is.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         balance: balance,
         lastActivityAt: lastActivityAt,
         referralCode: referralCode,
         referredByUserId: referredByUserId,
         referredBy: referredBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardAccount]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardAccount copyWith({
    Object? id = _Undefined,
    _is.UuidValue? userId,
    Object? user = _Undefined,
    int? balance,
    DateTime? lastActivityAt,
    String? referralCode,
    Object? referredByUserId = _Undefined,
    Object? referredBy = _Undefined,
    DateTime? createdAt,
  }) {
    return RewardAccount(
      id: id is _is.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      balance: balance ?? this.balance,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      referralCode: referralCode ?? this.referralCode,
      referredByUserId: referredByUserId is _is.UuidValue?
          ? referredByUserId
          : this.referredByUserId,
      referredBy: referredBy is _iqzoui01.User?
          ? referredBy
          : this.referredBy?.copyWith(),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RewardAccountUpdateTable extends _is.UpdateTable<RewardAccountTable> {
  RewardAccountUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<int, int> balance(int value) => _is.ColumnValue(
    table.balance,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastActivityAt(DateTime value) =>
      _is.ColumnValue(
        table.lastActivityAt,
        value,
      );

  _is.ColumnValue<String, String> referralCode(String value) => _is.ColumnValue(
    table.referralCode,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> referredByUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.referredByUserId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RewardAccountTable extends _is.Table<_is.UuidValue?> {
  RewardAccountTable({super.tableRelation})
    : super(tableName: 'reward_accounts') {
    updateTable = RewardAccountUpdateTable(this);
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    balance = _is.ColumnInt(
      'balance',
      this,
      hasDefault: true,
    );
    lastActivityAt = _is.ColumnDateTime(
      'lastActivityAt',
      this,
    );
    referralCode = _is.ColumnString(
      'referralCode',
      this,
    );
    referredByUserId = _is.ColumnUuid(
      'referredByUserId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RewardAccountUpdateTable updateTable;

  late final _is.ColumnUuid userId;

  _iqzoui01.UserTable? _user;

  late final _is.ColumnInt balance;

  /// El último movimiento que no fue un vencimiento.
  late final _is.ColumnDateTime lastActivityAt;

  /// 8 caracteres sin 0/O/1/I: lo comparte para invitar.
  late final _is.ColumnString referralCode;

  /// Quién lo invitó: se elige una vez, antes de su primer pedido.
  late final _is.ColumnUuid referredByUserId;

  _iqzoui01.UserTable? _referredBy;

  late final _is.ColumnDateTime createdAt;

  _iqzoui01.UserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: RewardAccount.t.userId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  _iqzoui01.UserTable get referredBy {
    if (_referredBy != null) return _referredBy!;
    _referredBy = _is.createRelationTable(
      relationFieldName: 'referredBy',
      field: RewardAccount.t.referredByUserId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _referredBy!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    balance,
    lastActivityAt,
    referralCode,
    referredByUserId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'user') {
      return user;
    }
    if (relationField == 'referredBy') {
      return referredBy;
    }
    return null;
  }
}

class RewardAccountInclude extends _is.IncludeObject {
  RewardAccountInclude._({
    _iqzoui01.UserInclude? user,
    _iqzoui01.UserInclude? referredBy,
  }) {
    _user = user;
    _referredBy = referredBy;
  }

  _iqzoui01.UserInclude? _user;

  _iqzoui01.UserInclude? _referredBy;

  @override
  Map<String, _is.Include?> get includes => {
    'user': _user,
    'referredBy': _referredBy,
  };

  @override
  _is.Table<_is.UuidValue?> get table => RewardAccount.t;
}

class RewardAccountIncludeList extends _is.IncludeList {
  RewardAccountIncludeList._({
    _is.WhereExpressionBuilder<RewardAccountTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardAccount.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardAccount.t;
}

class RewardAccountRepository {
  const RewardAccountRepository._();

  final attachRow = const RewardAccountAttachRowRepository._();

  final detachRow = const RewardAccountDetachRowRepository._();

  /// Returns a list of [RewardAccount]s matching the given query parameters.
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
  Future<List<RewardAccount>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardAccountTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    _is.Transaction? transaction,
    RewardAccountInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardAccount>(
      where: where?.call(RewardAccount.t),
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardAccount] matching the given query parameters.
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
  Future<RewardAccount?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardAccountTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    _is.Transaction? transaction,
    RewardAccountInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardAccount>(
      where: where?.call(RewardAccount.t),
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardAccount] by its [id] or null if no such row exists.
  Future<RewardAccount?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardAccountInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardAccount>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardAccount]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardAccount]s will have their `id` fields set.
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
  Future<List<RewardAccount>> insert(
    _is.DatabaseSession session,
    List<RewardAccount> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardAccount>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardAccount] and returns the inserted row.
  ///
  /// The returned [RewardAccount] will have its `id` field set.
  Future<RewardAccount> insertRow(
    _is.DatabaseSession session,
    RewardAccount row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardAccount>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardAccount]s in the list and returns the resulting rows.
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
  /// The returned [RewardAccount]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardAccount>> upsert(
    _is.DatabaseSession session,
    List<RewardAccount> rows, {
    required _is.ColumnSelections<RewardAccountTable> conflictColumns,
    _is.ColumnSelections<RewardAccountTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardAccountTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardAccount>(
      rows,
      conflictColumns: conflictColumns(RewardAccount.t),
      updateColumns: updateColumns?.call(RewardAccount.t),
      updateWhere: updateWhere?.call(RewardAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardAccount] and returns the resulting row.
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
  /// The returned [RewardAccount] will have its `id` field set.
  Future<RewardAccount?> upsertRow(
    _is.DatabaseSession session,
    RewardAccount row, {
    required _is.ColumnSelections<RewardAccountTable> conflictColumns,
    _is.ColumnSelections<RewardAccountTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardAccountTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardAccount>(
      row,
      conflictColumns: conflictColumns(RewardAccount.t),
      updateColumns: updateColumns?.call(RewardAccount.t),
      updateWhere: updateWhere?.call(RewardAccount.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardAccount]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardAccount>> update(
    _is.DatabaseSession session,
    List<RewardAccount> rows, {
    _is.ColumnSelections<RewardAccountTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardAccount>(
      rows,
      columns: columns?.call(RewardAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardAccount]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardAccount> updateRow(
    _is.DatabaseSession session,
    RewardAccount row, {
    _is.ColumnSelections<RewardAccountTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardAccount>(
      row,
      columns: columns?.call(RewardAccount.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardAccount] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardAccount?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardAccountUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardAccount>(
      id,
      columnValues: columnValues(RewardAccount.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardAccount]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardAccount>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardAccountUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardAccountTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardAccount>(
      columnValues: columnValues(RewardAccount.t.updateTable),
      where: where(RewardAccount.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardAccount]s in the list and returns the deleted rows.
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
  Future<List<RewardAccount>> delete(
    _is.DatabaseSession session,
    List<RewardAccount> rows, {
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardAccount>(
      rows,
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardAccount].
  Future<RewardAccount> deleteRow(
    _is.DatabaseSession session,
    RewardAccount row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardAccount>(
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
  Future<List<RewardAccount>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardAccountTable> where,
    _is.OrderByBuilder<RewardAccountTable>? orderBy,
    _is.OrderByListBuilder<RewardAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardAccount>(
      where: where(RewardAccount.t),
      orderBy: orderBy?.call(RewardAccount.t),
      orderByList: orderByList?.call(RewardAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardAccountTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardAccount>(
      where: where?.call(RewardAccount.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardAccount] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardAccountTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardAccount>(
      where: where(RewardAccount.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardAccountAttachRowRepository {
  const RewardAccountAttachRowRepository._();

  /// Creates a relation between the given [RewardAccount] and [User]
  /// by setting the [RewardAccount]'s foreign key `userId` to refer to the [User].
  Future<void> user(
    _is.DatabaseSession session,
    RewardAccount rewardAccount,
    _iqzoui01.User user, {
    _is.Transaction? transaction,
  }) async {
    if (rewardAccount.id == null) {
      throw ArgumentError.notNull('rewardAccount.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $rewardAccount = rewardAccount.copyWith(userId: user.id);
    await session.db.updateRow<RewardAccount>(
      $rewardAccount,
      columns: [RewardAccount.t.userId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RewardAccount] and [User]
  /// by setting the [RewardAccount]'s foreign key `referredByUserId` to refer to the [User].
  Future<void> referredBy(
    _is.DatabaseSession session,
    RewardAccount rewardAccount,
    _iqzoui01.User referredBy, {
    _is.Transaction? transaction,
  }) async {
    if (rewardAccount.id == null) {
      throw ArgumentError.notNull('rewardAccount.id');
    }
    if (referredBy.id == null) {
      throw ArgumentError.notNull('referredBy.id');
    }

    var $rewardAccount = rewardAccount.copyWith(
      referredByUserId: referredBy.id,
    );
    await session.db.updateRow<RewardAccount>(
      $rewardAccount,
      columns: [RewardAccount.t.referredByUserId],
      transaction: transaction,
    );
  }
}

class RewardAccountDetachRowRepository {
  const RewardAccountDetachRowRepository._();

  /// Detaches the relation between this [RewardAccount] and the [User] set in `referredBy`
  /// by setting the [RewardAccount]'s foreign key `referredByUserId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> referredBy(
    _is.DatabaseSession session,
    RewardAccount rewardAccount, {
    _is.Transaction? transaction,
  }) async {
    if (rewardAccount.id == null) {
      throw ArgumentError.notNull('rewardAccount.id');
    }

    var $rewardAccount = rewardAccount.copyWith(referredByUserId: null);
    await session.db.updateRow<RewardAccount>(
      $rewardAccount,
      columns: [RewardAccount.t.referredByUserId],
      transaction: transaction,
    );
  }
}
