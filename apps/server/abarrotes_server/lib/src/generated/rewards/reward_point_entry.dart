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
import '../rewards/reward_entry_kind.dart' as _iobmm58r;
import '../rewards/reward_rule.dart' as _ix3vyrf7;
import '../rewards/reward_voucher.dart' as _i41h216e;
import '../users/user.dart' as _iqzoui01;

/// Un movimiento del libro de puntos: el saldo de la cuenta es la suma de
/// los suyos. idempotencyKey (única) evita repetir lo automático: un pedido
/// ("order:<id>"), un hito ("milestone:<hito>:<cliente>") o un referido
/// ("referral:<invitado>:<rol>"). Lo manual (ajustes, vencimientos) va sin.
abstract class RewardPointEntry
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardPointEntry._({
    this.id,
    required this.userId,
    this.user,
    required this.points,
    required this.kind,
    this.ruleId,
    this.rule,
    this.orderId,
    this.voucherId,
    this.voucher,
    this.staffEmail,
    this.reason,
    this.idempotencyKey,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RewardPointEntry({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required int points,
    required _iobmm58r.RewardEntryKind kind,
    _is.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _is.UuidValue? orderId,
    _is.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  }) = _RewardPointEntryImpl;

  factory RewardPointEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardPointEntry(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      points: jsonSerialization['points'] as int,
      kind: _iobmm58r.RewardEntryKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      ruleId: jsonSerialization['ruleId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['ruleId']),
      rule: jsonSerialization['rule'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_ix3vyrf7.RewardRule>(
              jsonSerialization['rule'],
            ),
      orderId: jsonSerialization['orderId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['orderId']),
      voucherId: jsonSerialization['voucherId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['voucherId']),
      voucher: jsonSerialization['voucher'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_i41h216e.RewardVoucher>(
              jsonSerialization['voucher'],
            ),
      staffEmail: jsonSerialization['staffEmail'] as String?,
      reason: jsonSerialization['reason'] as String?,
      idempotencyKey: jsonSerialization['idempotencyKey'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RewardPointEntryTable();

  static const db = RewardPointEntryRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue userId;

  _iqzoui01.User? user;

  /// Positivo al ganar o devolver; negativo al canjear, vencer o quitar.
  int points;

  _iobmm58r.RewardEntryKind kind;

  _is.UuidValue? ruleId;

  /// La regla que dio los puntos, si fue una.
  _ix3vyrf7.RewardRule? rule;

  /// El pedido que dio los puntos (sin relación: pedidos no depende de
  /// recompensas).
  _is.UuidValue? orderId;

  _is.UuidValue? voucherId;

  /// El vale de un canje o de una devolución.
  _i41h216e.RewardVoucher? voucher;

  /// Quién hizo el ajuste.
  String? staffEmail;

  /// El motivo de un ajuste.
  String? reason;

  String? idempotencyKey;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardPointEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardPointEntry copyWith({
    _is.UuidValue? id,
    _is.UuidValue? userId,
    _iqzoui01.User? user,
    int? points,
    _iobmm58r.RewardEntryKind? kind,
    _is.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _is.UuidValue? orderId,
    _is.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardPointEntry',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'points': points,
      'kind': kind.toJson(),
      if (ruleId != null) 'ruleId': ruleId?.toJson(),
      if (rule != null) 'rule': rule?.toJson(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (voucherId != null) 'voucherId': voucherId?.toJson(),
      if (voucher != null) 'voucher': voucher?.toJson(),
      if (staffEmail != null) 'staffEmail': staffEmail,
      if (reason != null) 'reason': reason,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardPointEntry',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'points': points,
      'kind': kind.toJson(),
      if (ruleId != null) 'ruleId': ruleId?.toJson(),
      if (rule != null) 'rule': rule?.toJsonForProtocol(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (voucherId != null) 'voucherId': voucherId?.toJson(),
      if (voucher != null) 'voucher': voucher?.toJsonForProtocol(),
      if (staffEmail != null) 'staffEmail': staffEmail,
      if (reason != null) 'reason': reason,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      'createdAt': createdAt.toJson(),
    };
  }

  static RewardPointEntryInclude include({
    _iqzoui01.UserInclude? user,
    _ix3vyrf7.RewardRuleInclude? rule,
    _i41h216e.RewardVoucherInclude? voucher,
  }) {
    return RewardPointEntryInclude._(
      user: user,
      rule: rule,
      voucher: voucher,
    );
  }

  static RewardPointEntryIncludeList includeList({
    _is.WhereExpressionBuilder<RewardPointEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    RewardPointEntryInclude? include,
  }) {
    return RewardPointEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardPointEntryImpl extends RewardPointEntry {
  _RewardPointEntryImpl({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required int points,
    required _iobmm58r.RewardEntryKind kind,
    _is.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _is.UuidValue? orderId,
    _is.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         points: points,
         kind: kind,
         ruleId: ruleId,
         rule: rule,
         orderId: orderId,
         voucherId: voucherId,
         voucher: voucher,
         staffEmail: staffEmail,
         reason: reason,
         idempotencyKey: idempotencyKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardPointEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardPointEntry copyWith({
    Object? id = _Undefined,
    _is.UuidValue? userId,
    Object? user = _Undefined,
    int? points,
    _iobmm58r.RewardEntryKind? kind,
    Object? ruleId = _Undefined,
    Object? rule = _Undefined,
    Object? orderId = _Undefined,
    Object? voucherId = _Undefined,
    Object? voucher = _Undefined,
    Object? staffEmail = _Undefined,
    Object? reason = _Undefined,
    Object? idempotencyKey = _Undefined,
    DateTime? createdAt,
  }) {
    return RewardPointEntry(
      id: id is _is.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      points: points ?? this.points,
      kind: kind ?? this.kind,
      ruleId: ruleId is _is.UuidValue? ? ruleId : this.ruleId,
      rule: rule is _ix3vyrf7.RewardRule? ? rule : this.rule?.copyWith(),
      orderId: orderId is _is.UuidValue? ? orderId : this.orderId,
      voucherId: voucherId is _is.UuidValue? ? voucherId : this.voucherId,
      voucher: voucher is _i41h216e.RewardVoucher?
          ? voucher
          : this.voucher?.copyWith(),
      staffEmail: staffEmail is String? ? staffEmail : this.staffEmail,
      reason: reason is String? ? reason : this.reason,
      idempotencyKey: idempotencyKey is String?
          ? idempotencyKey
          : this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RewardPointEntryUpdateTable
    extends _is.UpdateTable<RewardPointEntryTable> {
  RewardPointEntryUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<int, int> points(int value) => _is.ColumnValue(
    table.points,
    value,
  );

  _is.ColumnValue<_iobmm58r.RewardEntryKind, _iobmm58r.RewardEntryKind> kind(
    _iobmm58r.RewardEntryKind value,
  ) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> ruleId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.ruleId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> orderId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.orderId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> voucherId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.voucherId,
    value,
  );

  _is.ColumnValue<String, String> staffEmail(String? value) => _is.ColumnValue(
    table.staffEmail,
    value,
  );

  _is.ColumnValue<String, String> reason(String? value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<String, String> idempotencyKey(String? value) =>
      _is.ColumnValue(
        table.idempotencyKey,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RewardPointEntryTable extends _is.Table<_is.UuidValue?> {
  RewardPointEntryTable({super.tableRelation})
    : super(tableName: 'reward_point_entries') {
    updateTable = RewardPointEntryUpdateTable(this);
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    points = _is.ColumnInt(
      'points',
      this,
    );
    kind = _is.ColumnEnum(
      'kind',
      this,
      _is.EnumSerialization.byName,
    );
    ruleId = _is.ColumnUuid(
      'ruleId',
      this,
    );
    orderId = _is.ColumnUuid(
      'orderId',
      this,
    );
    voucherId = _is.ColumnUuid(
      'voucherId',
      this,
    );
    staffEmail = _is.ColumnString(
      'staffEmail',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    idempotencyKey = _is.ColumnString(
      'idempotencyKey',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RewardPointEntryUpdateTable updateTable;

  late final _is.ColumnUuid userId;

  _iqzoui01.UserTable? _user;

  /// Positivo al ganar o devolver; negativo al canjear, vencer o quitar.
  late final _is.ColumnInt points;

  late final _is.ColumnEnum<_iobmm58r.RewardEntryKind> kind;

  late final _is.ColumnUuid ruleId;

  /// La regla que dio los puntos, si fue una.
  _ix3vyrf7.RewardRuleTable? _rule;

  /// El pedido que dio los puntos (sin relación: pedidos no depende de
  /// recompensas).
  late final _is.ColumnUuid orderId;

  late final _is.ColumnUuid voucherId;

  /// El vale de un canje o de una devolución.
  _i41h216e.RewardVoucherTable? _voucher;

  /// Quién hizo el ajuste.
  late final _is.ColumnString staffEmail;

  /// El motivo de un ajuste.
  late final _is.ColumnString reason;

  late final _is.ColumnString idempotencyKey;

  late final _is.ColumnDateTime createdAt;

  _iqzoui01.UserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: RewardPointEntry.t.userId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  _ix3vyrf7.RewardRuleTable get rule {
    if (_rule != null) return _rule!;
    _rule = _is.createRelationTable(
      relationFieldName: 'rule',
      field: RewardPointEntry.t.ruleId,
      foreignField: _ix3vyrf7.RewardRule.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ix3vyrf7.RewardRuleTable(tableRelation: foreignTableRelation),
    );
    return _rule!;
  }

  _i41h216e.RewardVoucherTable get voucher {
    if (_voucher != null) return _voucher!;
    _voucher = _is.createRelationTable(
      relationFieldName: 'voucher',
      field: RewardPointEntry.t.voucherId,
      foreignField: _i41h216e.RewardVoucher.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i41h216e.RewardVoucherTable(tableRelation: foreignTableRelation),
    );
    return _voucher!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    points,
    kind,
    ruleId,
    orderId,
    voucherId,
    staffEmail,
    reason,
    idempotencyKey,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'user') {
      return user;
    }
    if (relationField == 'rule') {
      return rule;
    }
    if (relationField == 'voucher') {
      return voucher;
    }
    return null;
  }
}

class RewardPointEntryInclude extends _is.IncludeObject {
  RewardPointEntryInclude._({
    _iqzoui01.UserInclude? user,
    _ix3vyrf7.RewardRuleInclude? rule,
    _i41h216e.RewardVoucherInclude? voucher,
  }) {
    _user = user;
    _rule = rule;
    _voucher = voucher;
  }

  _iqzoui01.UserInclude? _user;

  _ix3vyrf7.RewardRuleInclude? _rule;

  _i41h216e.RewardVoucherInclude? _voucher;

  @override
  Map<String, _is.Include?> get includes => {
    'user': _user,
    'rule': _rule,
    'voucher': _voucher,
  };

  @override
  _is.Table<_is.UuidValue?> get table => RewardPointEntry.t;
}

class RewardPointEntryIncludeList extends _is.IncludeList {
  RewardPointEntryIncludeList._({
    _is.WhereExpressionBuilder<RewardPointEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardPointEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardPointEntry.t;
}

class RewardPointEntryRepository {
  const RewardPointEntryRepository._();

  final attachRow = const RewardPointEntryAttachRowRepository._();

  final detachRow = const RewardPointEntryDetachRowRepository._();

  /// Returns a list of [RewardPointEntry]s matching the given query parameters.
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
  Future<List<RewardPointEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardPointEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    _is.Transaction? transaction,
    RewardPointEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardPointEntry>(
      where: where?.call(RewardPointEntry.t),
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardPointEntry] matching the given query parameters.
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
  Future<RewardPointEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardPointEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    _is.Transaction? transaction,
    RewardPointEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardPointEntry>(
      where: where?.call(RewardPointEntry.t),
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardPointEntry] by its [id] or null if no such row exists.
  Future<RewardPointEntry?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardPointEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardPointEntry>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardPointEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardPointEntry]s will have their `id` fields set.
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
  Future<List<RewardPointEntry>> insert(
    _is.DatabaseSession session,
    List<RewardPointEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardPointEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardPointEntry] and returns the inserted row.
  ///
  /// The returned [RewardPointEntry] will have its `id` field set.
  Future<RewardPointEntry> insertRow(
    _is.DatabaseSession session,
    RewardPointEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardPointEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardPointEntry]s in the list and returns the resulting rows.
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
  /// The returned [RewardPointEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardPointEntry>> upsert(
    _is.DatabaseSession session,
    List<RewardPointEntry> rows, {
    required _is.ColumnSelections<RewardPointEntryTable> conflictColumns,
    _is.ColumnSelections<RewardPointEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardPointEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardPointEntry>(
      rows,
      conflictColumns: conflictColumns(RewardPointEntry.t),
      updateColumns: updateColumns?.call(RewardPointEntry.t),
      updateWhere: updateWhere?.call(RewardPointEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardPointEntry] and returns the resulting row.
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
  /// The returned [RewardPointEntry] will have its `id` field set.
  Future<RewardPointEntry?> upsertRow(
    _is.DatabaseSession session,
    RewardPointEntry row, {
    required _is.ColumnSelections<RewardPointEntryTable> conflictColumns,
    _is.ColumnSelections<RewardPointEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardPointEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardPointEntry>(
      row,
      conflictColumns: conflictColumns(RewardPointEntry.t),
      updateColumns: updateColumns?.call(RewardPointEntry.t),
      updateWhere: updateWhere?.call(RewardPointEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardPointEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardPointEntry>> update(
    _is.DatabaseSession session,
    List<RewardPointEntry> rows, {
    _is.ColumnSelections<RewardPointEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardPointEntry>(
      rows,
      columns: columns?.call(RewardPointEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardPointEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardPointEntry> updateRow(
    _is.DatabaseSession session,
    RewardPointEntry row, {
    _is.ColumnSelections<RewardPointEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardPointEntry>(
      row,
      columns: columns?.call(RewardPointEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardPointEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardPointEntry?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardPointEntryUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardPointEntry>(
      id,
      columnValues: columnValues(RewardPointEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardPointEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardPointEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardPointEntryUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<RewardPointEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardPointEntry>(
      columnValues: columnValues(RewardPointEntry.t.updateTable),
      where: where(RewardPointEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardPointEntry]s in the list and returns the deleted rows.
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
  Future<List<RewardPointEntry>> delete(
    _is.DatabaseSession session,
    List<RewardPointEntry> rows, {
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardPointEntry>(
      rows,
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardPointEntry].
  Future<RewardPointEntry> deleteRow(
    _is.DatabaseSession session,
    RewardPointEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardPointEntry>(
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
  Future<List<RewardPointEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardPointEntryTable> where,
    _is.OrderByBuilder<RewardPointEntryTable>? orderBy,
    _is.OrderByListBuilder<RewardPointEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardPointEntry>(
      where: where(RewardPointEntry.t),
      orderBy: orderBy?.call(RewardPointEntry.t),
      orderByList: orderByList?.call(RewardPointEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardPointEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardPointEntry>(
      where: where?.call(RewardPointEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardPointEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardPointEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardPointEntry>(
      where: where(RewardPointEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardPointEntryAttachRowRepository {
  const RewardPointEntryAttachRowRepository._();

  /// Creates a relation between the given [RewardPointEntry] and [User]
  /// by setting the [RewardPointEntry]'s foreign key `userId` to refer to the [User].
  Future<void> user(
    _is.DatabaseSession session,
    RewardPointEntry rewardPointEntry,
    _iqzoui01.User user, {
    _is.Transaction? transaction,
  }) async {
    if (rewardPointEntry.id == null) {
      throw ArgumentError.notNull('rewardPointEntry.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $rewardPointEntry = rewardPointEntry.copyWith(userId: user.id);
    await session.db.updateRow<RewardPointEntry>(
      $rewardPointEntry,
      columns: [RewardPointEntry.t.userId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RewardPointEntry] and [RewardRule]
  /// by setting the [RewardPointEntry]'s foreign key `ruleId` to refer to the [RewardRule].
  Future<void> rule(
    _is.DatabaseSession session,
    RewardPointEntry rewardPointEntry,
    _ix3vyrf7.RewardRule rule, {
    _is.Transaction? transaction,
  }) async {
    if (rewardPointEntry.id == null) {
      throw ArgumentError.notNull('rewardPointEntry.id');
    }
    if (rule.id == null) {
      throw ArgumentError.notNull('rule.id');
    }

    var $rewardPointEntry = rewardPointEntry.copyWith(ruleId: rule.id);
    await session.db.updateRow<RewardPointEntry>(
      $rewardPointEntry,
      columns: [RewardPointEntry.t.ruleId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RewardPointEntry] and [RewardVoucher]
  /// by setting the [RewardPointEntry]'s foreign key `voucherId` to refer to the [RewardVoucher].
  Future<void> voucher(
    _is.DatabaseSession session,
    RewardPointEntry rewardPointEntry,
    _i41h216e.RewardVoucher voucher, {
    _is.Transaction? transaction,
  }) async {
    if (rewardPointEntry.id == null) {
      throw ArgumentError.notNull('rewardPointEntry.id');
    }
    if (voucher.id == null) {
      throw ArgumentError.notNull('voucher.id');
    }

    var $rewardPointEntry = rewardPointEntry.copyWith(voucherId: voucher.id);
    await session.db.updateRow<RewardPointEntry>(
      $rewardPointEntry,
      columns: [RewardPointEntry.t.voucherId],
      transaction: transaction,
    );
  }
}

class RewardPointEntryDetachRowRepository {
  const RewardPointEntryDetachRowRepository._();

  /// Detaches the relation between this [RewardPointEntry] and the [RewardRule] set in `rule`
  /// by setting the [RewardPointEntry]'s foreign key `ruleId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> rule(
    _is.DatabaseSession session,
    RewardPointEntry rewardPointEntry, {
    _is.Transaction? transaction,
  }) async {
    if (rewardPointEntry.id == null) {
      throw ArgumentError.notNull('rewardPointEntry.id');
    }

    var $rewardPointEntry = rewardPointEntry.copyWith(ruleId: null);
    await session.db.updateRow<RewardPointEntry>(
      $rewardPointEntry,
      columns: [RewardPointEntry.t.ruleId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [RewardPointEntry] and the [RewardVoucher] set in `voucher`
  /// by setting the [RewardPointEntry]'s foreign key `voucherId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> voucher(
    _is.DatabaseSession session,
    RewardPointEntry rewardPointEntry, {
    _is.Transaction? transaction,
  }) async {
    if (rewardPointEntry.id == null) {
      throw ArgumentError.notNull('rewardPointEntry.id');
    }

    var $rewardPointEntry = rewardPointEntry.copyWith(voucherId: null);
    await session.db.updateRow<RewardPointEntry>(
      $rewardPointEntry,
      columns: [RewardPointEntry.t.voucherId],
      transaction: transaction,
    );
  }
}
