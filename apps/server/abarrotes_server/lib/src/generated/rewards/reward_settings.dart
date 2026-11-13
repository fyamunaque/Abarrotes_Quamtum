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

/// La configuración de las recompensas. Hay un solo registro: singleton es
/// siempre true y su índice único no deja crear otro.
abstract class RewardSettings
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardSettings._({
    this.id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    this.updatedByUserId,
    this.updatedBy,
  }) : singleton = singleton ?? true,
       enabled = enabled ?? false,
       inactivityMonths = inactivityMonths ?? 12,
       vipMultiplierPercent = vipMultiplierPercent ?? 100,
       pointsName = pointsName ?? 'puntos',
       updatedAt = updatedAt ?? DateTime.now();

  factory RewardSettings({
    _is.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  }) = _RewardSettingsImpl;

  factory RewardSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardSettings(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      singleton: jsonSerialization['singleton'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['singleton']),
      enabled: jsonSerialization['enabled'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      inactivityMonths: jsonSerialization['inactivityMonths'] as int?,
      vipMultiplierPercent: jsonSerialization['vipMultiplierPercent'] as int?,
      pointsName: jsonSerialization['pointsName'] as String?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      updatedByUserId: jsonSerialization['updatedByUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['updatedByUserId'],
            ),
      updatedBy: jsonSerialization['updatedBy'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['updatedBy'],
            ),
    );
  }

  static final t = RewardSettingsTable();

  static const db = RewardSettingsRepository._();

  @override
  _is.UuidValue? id;

  bool singleton;

  /// Encendido, la tienda muestra las recompensas y se ganan y canjean
  /// puntos. Apagado, el saldo se conserva y los vales ya dados sirven.
  bool enabled;

  /// Meses sin actividad para que venza todo el saldo (de 1 a 60). Null:
  /// nunca vence. Ojo: el constructor pone 12 si no se pasa; para dejarlo
  /// en null, copyWith(inactivityMonths: null).
  int? inactivityMonths;

  /// El multiplicador de los VIP, en porcentaje (de 100 a 500): 150 es ×1,5.
  int vipMultiplierPercent;

  /// Cómo se llaman los puntos para el cliente, en plural.
  String pointsName;

  DateTime updatedAt;

  /// Quién la editó por última vez.
  _is.UuidValue? updatedByUserId;

  _iqzoui01.User? updatedBy;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardSettings copyWith({
    _is.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardSettings',
      if (id != null) 'id': id?.toJson(),
      'singleton': singleton,
      'enabled': enabled,
      if (inactivityMonths != null) 'inactivityMonths': inactivityMonths,
      'vipMultiplierPercent': vipMultiplierPercent,
      'pointsName': pointsName,
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
      if (updatedBy != null) 'updatedBy': updatedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardSettings',
      if (id != null) 'id': id?.toJson(),
      'singleton': singleton,
      'enabled': enabled,
      if (inactivityMonths != null) 'inactivityMonths': inactivityMonths,
      'vipMultiplierPercent': vipMultiplierPercent,
      'pointsName': pointsName,
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
      if (updatedBy != null) 'updatedBy': updatedBy?.toJsonForProtocol(),
    };
  }

  static RewardSettingsInclude include({_iqzoui01.UserInclude? updatedBy}) {
    return RewardSettingsInclude._(updatedBy: updatedBy);
  }

  static RewardSettingsIncludeList includeList({
    _is.WhereExpressionBuilder<RewardSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    RewardSettingsInclude? include,
  }) {
    return RewardSettingsIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardSettingsImpl extends RewardSettings {
  _RewardSettingsImpl({
    _is.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  }) : super._(
         id: id,
         singleton: singleton,
         enabled: enabled,
         inactivityMonths: inactivityMonths,
         vipMultiplierPercent: vipMultiplierPercent,
         pointsName: pointsName,
         updatedAt: updatedAt,
         updatedByUserId: updatedByUserId,
         updatedBy: updatedBy,
       );

  /// Returns a shallow copy of this [RewardSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardSettings copyWith({
    Object? id = _Undefined,
    bool? singleton,
    bool? enabled,
    Object? inactivityMonths = _Undefined,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    Object? updatedByUserId = _Undefined,
    Object? updatedBy = _Undefined,
  }) {
    return RewardSettings(
      id: id is _is.UuidValue? ? id : this.id,
      singleton: singleton ?? this.singleton,
      enabled: enabled ?? this.enabled,
      inactivityMonths: inactivityMonths is int?
          ? inactivityMonths
          : this.inactivityMonths,
      vipMultiplierPercent: vipMultiplierPercent ?? this.vipMultiplierPercent,
      pointsName: pointsName ?? this.pointsName,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByUserId: updatedByUserId is _is.UuidValue?
          ? updatedByUserId
          : this.updatedByUserId,
      updatedBy: updatedBy is _iqzoui01.User?
          ? updatedBy
          : this.updatedBy?.copyWith(),
    );
  }
}

class RewardSettingsUpdateTable extends _is.UpdateTable<RewardSettingsTable> {
  RewardSettingsUpdateTable(super.table);

  _is.ColumnValue<bool, bool> singleton(bool value) => _is.ColumnValue(
    table.singleton,
    value,
  );

  _is.ColumnValue<bool, bool> enabled(bool value) => _is.ColumnValue(
    table.enabled,
    value,
  );

  _is.ColumnValue<int, int> inactivityMonths(int? value) => _is.ColumnValue(
    table.inactivityMonths,
    value,
  );

  _is.ColumnValue<int, int> vipMultiplierPercent(int value) => _is.ColumnValue(
    table.vipMultiplierPercent,
    value,
  );

  _is.ColumnValue<String, String> pointsName(String value) => _is.ColumnValue(
    table.pointsName,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> updatedByUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.updatedByUserId,
    value,
  );
}

class RewardSettingsTable extends _is.Table<_is.UuidValue?> {
  RewardSettingsTable({super.tableRelation})
    : super(tableName: 'reward_settings') {
    updateTable = RewardSettingsUpdateTable(this);
    singleton = _is.ColumnBool(
      'singleton',
      this,
      hasDefault: true,
    );
    enabled = _is.ColumnBool(
      'enabled',
      this,
      hasDefault: true,
    );
    inactivityMonths = _is.ColumnInt(
      'inactivityMonths',
      this,
      hasDefault: true,
    );
    vipMultiplierPercent = _is.ColumnInt(
      'vipMultiplierPercent',
      this,
      hasDefault: true,
    );
    pointsName = _is.ColumnString(
      'pointsName',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
    updatedByUserId = _is.ColumnUuid(
      'updatedByUserId',
      this,
    );
  }

  late final RewardSettingsUpdateTable updateTable;

  late final _is.ColumnBool singleton;

  /// Encendido, la tienda muestra las recompensas y se ganan y canjean
  /// puntos. Apagado, el saldo se conserva y los vales ya dados sirven.
  late final _is.ColumnBool enabled;

  /// Meses sin actividad para que venza todo el saldo (de 1 a 60). Null:
  /// nunca vence. Ojo: el constructor pone 12 si no se pasa; para dejarlo
  /// en null, copyWith(inactivityMonths: null).
  late final _is.ColumnInt inactivityMonths;

  /// El multiplicador de los VIP, en porcentaje (de 100 a 500): 150 es ×1,5.
  late final _is.ColumnInt vipMultiplierPercent;

  /// Cómo se llaman los puntos para el cliente, en plural.
  late final _is.ColumnString pointsName;

  late final _is.ColumnDateTime updatedAt;

  /// Quién la editó por última vez.
  late final _is.ColumnUuid updatedByUserId;

  _iqzoui01.UserTable? _updatedBy;

  _iqzoui01.UserTable get updatedBy {
    if (_updatedBy != null) return _updatedBy!;
    _updatedBy = _is.createRelationTable(
      relationFieldName: 'updatedBy',
      field: RewardSettings.t.updatedByUserId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _updatedBy!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    singleton,
    enabled,
    inactivityMonths,
    vipMultiplierPercent,
    pointsName,
    updatedAt,
    updatedByUserId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'updatedBy') {
      return updatedBy;
    }
    return null;
  }
}

class RewardSettingsInclude extends _is.IncludeObject {
  RewardSettingsInclude._({_iqzoui01.UserInclude? updatedBy}) {
    _updatedBy = updatedBy;
  }

  _iqzoui01.UserInclude? _updatedBy;

  @override
  Map<String, _is.Include?> get includes => {'updatedBy': _updatedBy};

  @override
  _is.Table<_is.UuidValue?> get table => RewardSettings.t;
}

class RewardSettingsIncludeList extends _is.IncludeList {
  RewardSettingsIncludeList._({
    _is.WhereExpressionBuilder<RewardSettingsTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardSettings.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardSettings.t;
}

class RewardSettingsRepository {
  const RewardSettingsRepository._();

  final attachRow = const RewardSettingsAttachRowRepository._();

  final detachRow = const RewardSettingsDetachRowRepository._();

  /// Returns a list of [RewardSettings]s matching the given query parameters.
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
  Future<List<RewardSettings>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    _is.Transaction? transaction,
    RewardSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardSettings>(
      where: where?.call(RewardSettings.t),
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardSettings] matching the given query parameters.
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
  Future<RewardSettings?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardSettingsTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    _is.Transaction? transaction,
    RewardSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardSettings>(
      where: where?.call(RewardSettings.t),
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardSettings] by its [id] or null if no such row exists.
  Future<RewardSettings?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardSettings>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardSettings]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardSettings]s will have their `id` fields set.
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
  Future<List<RewardSettings>> insert(
    _is.DatabaseSession session,
    List<RewardSettings> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardSettings>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardSettings] and returns the inserted row.
  ///
  /// The returned [RewardSettings] will have its `id` field set.
  Future<RewardSettings> insertRow(
    _is.DatabaseSession session,
    RewardSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardSettings>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardSettings]s in the list and returns the resulting rows.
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
  /// The returned [RewardSettings]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardSettings>> upsert(
    _is.DatabaseSession session,
    List<RewardSettings> rows, {
    required _is.ColumnSelections<RewardSettingsTable> conflictColumns,
    _is.ColumnSelections<RewardSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardSettingsTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardSettings>(
      rows,
      conflictColumns: conflictColumns(RewardSettings.t),
      updateColumns: updateColumns?.call(RewardSettings.t),
      updateWhere: updateWhere?.call(RewardSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardSettings] and returns the resulting row.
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
  /// The returned [RewardSettings] will have its `id` field set.
  Future<RewardSettings?> upsertRow(
    _is.DatabaseSession session,
    RewardSettings row, {
    required _is.ColumnSelections<RewardSettingsTable> conflictColumns,
    _is.ColumnSelections<RewardSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardSettingsTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardSettings>(
      row,
      conflictColumns: conflictColumns(RewardSettings.t),
      updateColumns: updateColumns?.call(RewardSettings.t),
      updateWhere: updateWhere?.call(RewardSettings.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardSettings]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardSettings>> update(
    _is.DatabaseSession session,
    List<RewardSettings> rows, {
    _is.ColumnSelections<RewardSettingsTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardSettings>(
      rows,
      columns: columns?.call(RewardSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardSettings]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardSettings> updateRow(
    _is.DatabaseSession session,
    RewardSettings row, {
    _is.ColumnSelections<RewardSettingsTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardSettings>(
      row,
      columns: columns?.call(RewardSettings.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardSettings] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardSettings?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardSettingsUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardSettings>(
      id,
      columnValues: columnValues(RewardSettings.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardSettings]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardSettings>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardSettingsUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardSettingsTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardSettings>(
      columnValues: columnValues(RewardSettings.t.updateTable),
      where: where(RewardSettings.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardSettings]s in the list and returns the deleted rows.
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
  Future<List<RewardSettings>> delete(
    _is.DatabaseSession session,
    List<RewardSettings> rows, {
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardSettings>(
      rows,
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardSettings].
  Future<RewardSettings> deleteRow(
    _is.DatabaseSession session,
    RewardSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardSettings>(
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
  Future<List<RewardSettings>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardSettingsTable> where,
    _is.OrderByBuilder<RewardSettingsTable>? orderBy,
    _is.OrderByListBuilder<RewardSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardSettings>(
      where: where(RewardSettings.t),
      orderBy: orderBy?.call(RewardSettings.t),
      orderByList: orderByList?.call(RewardSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardSettingsTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardSettings>(
      where: where?.call(RewardSettings.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardSettings] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardSettingsTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardSettings>(
      where: where(RewardSettings.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardSettingsAttachRowRepository {
  const RewardSettingsAttachRowRepository._();

  /// Creates a relation between the given [RewardSettings] and [User]
  /// by setting the [RewardSettings]'s foreign key `updatedByUserId` to refer to the [User].
  Future<void> updatedBy(
    _is.DatabaseSession session,
    RewardSettings rewardSettings,
    _iqzoui01.User updatedBy, {
    _is.Transaction? transaction,
  }) async {
    if (rewardSettings.id == null) {
      throw ArgumentError.notNull('rewardSettings.id');
    }
    if (updatedBy.id == null) {
      throw ArgumentError.notNull('updatedBy.id');
    }

    var $rewardSettings = rewardSettings.copyWith(
      updatedByUserId: updatedBy.id,
    );
    await session.db.updateRow<RewardSettings>(
      $rewardSettings,
      columns: [RewardSettings.t.updatedByUserId],
      transaction: transaction,
    );
  }
}

class RewardSettingsDetachRowRepository {
  const RewardSettingsDetachRowRepository._();

  /// Detaches the relation between this [RewardSettings] and the [User] set in `updatedBy`
  /// by setting the [RewardSettings]'s foreign key `updatedByUserId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> updatedBy(
    _is.DatabaseSession session,
    RewardSettings rewardSettings, {
    _is.Transaction? transaction,
  }) async {
    if (rewardSettings.id == null) {
      throw ArgumentError.notNull('rewardSettings.id');
    }

    var $rewardSettings = rewardSettings.copyWith(updatedByUserId: null);
    await session.db.updateRow<RewardSettings>(
      $rewardSettings,
      columns: [RewardSettings.t.updatedByUserId],
      transaction: transaction,
    );
  }
}
