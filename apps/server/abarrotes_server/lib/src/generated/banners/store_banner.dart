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
import 'package:serverpod/serverpod.dart' as _is;
import '../banners/banner_placement.dart' as _i1skkfdk;
import '../common/store_link_type.dart' as _if3e8vug;

/// Un banner de la portada: una imagen (de escritorio y, opcional, de
/// teléfono) que lleva a un lugar de la tienda. Lo sube el personal con
/// promotions.manage.
abstract class StoreBanner
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  StoreBanner._({
    this.id,
    required this.name,
    required this.placement,
    this.desktopImageUrl,
    this.phoneImageUrl,
    required this.targetType,
    this.targetId,
    this.targetSearch,
    this.startDate,
    this.endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.updatedByUserId,
  }) : active = active ?? false,
       position = position ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory StoreBanner({
    _is.UuidValue? id,
    required String name,
    required _i1skkfdk.BannerPlacement placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    required _if3e8vug.StoreLinkType targetType,
    _is.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
  }) = _StoreBannerImpl;

  factory StoreBanner.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoreBanner(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      placement: _i1skkfdk.BannerPlacement.fromJson(
        (jsonSerialization['placement'] as String),
      ),
      desktopImageUrl: jsonSerialization['desktopImageUrl'] as String?,
      phoneImageUrl: jsonSerialization['phoneImageUrl'] as String?,
      targetType: _if3e8vug.StoreLinkType.fromJson(
        (jsonSerialization['targetType'] as String),
      ),
      targetId: jsonSerialization['targetId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['targetId']),
      targetSearch: jsonSerialization['targetSearch'] as String?,
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
      position: jsonSerialization['position'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      updatedByUserId: jsonSerialization['updatedByUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['updatedByUserId'],
            ),
    );
  }

  static final t = StoreBannerTable();

  static const db = StoreBannerRepository._();

  @override
  _is.UuidValue? id;

  /// Para el panel y para lectores de pantalla.
  String name;

  _i1skkfdk.BannerPlacement placement;

  /// Las imágenes: una subida (/images/banners/…) o una URL http(s) externa,
  /// que sirve otro sitio; sin la de escritorio no se muestra ni se puede
  /// activar.
  String? desktopImageUrl;

  String? phoneImageUrl;

  /// A dónde lleva: el id de la categoría o del producto, o el texto de la
  /// búsqueda, según targetType.
  _if3e8vug.StoreLinkType targetType;

  _is.UuidValue? targetId;

  String? targetSearch;

  /// Los días en que sale (opcionales), como en las promociones: startDate a
  /// las 00:00 de Lima del primer día y endDate a las 00:00 del día
  /// siguiente al último (límite exclusivo).
  DateTime? startDate;

  DateTime? endDate;

  /// Apagado al crearlo: se prende con su imagen de escritorio.
  bool active;

  /// El orden dentro de su lugar (0 primero).
  int position;

  DateTime createdAt;

  /// Serverpod no tiene @updatedAt: lo actualiza quien lo modifica.
  DateTime updatedAt;

  _is.UuidValue? updatedByUserId;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [StoreBanner]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StoreBanner copyWith({
    _is.UuidValue? id,
    String? name,
    _i1skkfdk.BannerPlacement? placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    _if3e8vug.StoreLinkType? targetType,
    _is.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoreBanner',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'placement': placement.toJson(),
      if (desktopImageUrl != null) 'desktopImageUrl': desktopImageUrl,
      if (phoneImageUrl != null) 'phoneImageUrl': phoneImageUrl,
      'targetType': targetType.toJson(),
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetSearch != null) 'targetSearch': targetSearch,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'active': active,
      'position': position,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StoreBanner',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'placement': placement.toJson(),
      if (desktopImageUrl != null) 'desktopImageUrl': desktopImageUrl,
      if (phoneImageUrl != null) 'phoneImageUrl': phoneImageUrl,
      'targetType': targetType.toJson(),
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetSearch != null) 'targetSearch': targetSearch,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'active': active,
      'position': position,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
    };
  }

  static StoreBannerInclude include() {
    return StoreBannerInclude._();
  }

  static StoreBannerIncludeList includeList({
    _is.WhereExpressionBuilder<StoreBannerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    StoreBannerInclude? include,
  }) {
    return StoreBannerIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoreBannerImpl extends StoreBanner {
  _StoreBannerImpl({
    _is.UuidValue? id,
    required String name,
    required _i1skkfdk.BannerPlacement placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    required _if3e8vug.StoreLinkType targetType,
    _is.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _is.UuidValue? updatedByUserId,
  }) : super._(
         id: id,
         name: name,
         placement: placement,
         desktopImageUrl: desktopImageUrl,
         phoneImageUrl: phoneImageUrl,
         targetType: targetType,
         targetId: targetId,
         targetSearch: targetSearch,
         startDate: startDate,
         endDate: endDate,
         active: active,
         position: position,
         createdAt: createdAt,
         updatedAt: updatedAt,
         updatedByUserId: updatedByUserId,
       );

  /// Returns a shallow copy of this [StoreBanner]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StoreBanner copyWith({
    Object? id = _Undefined,
    String? name,
    _i1skkfdk.BannerPlacement? placement,
    Object? desktopImageUrl = _Undefined,
    Object? phoneImageUrl = _Undefined,
    _if3e8vug.StoreLinkType? targetType,
    Object? targetId = _Undefined,
    Object? targetSearch = _Undefined,
    Object? startDate = _Undefined,
    Object? endDate = _Undefined,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? updatedByUserId = _Undefined,
  }) {
    return StoreBanner(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      placement: placement ?? this.placement,
      desktopImageUrl: desktopImageUrl is String?
          ? desktopImageUrl
          : this.desktopImageUrl,
      phoneImageUrl: phoneImageUrl is String?
          ? phoneImageUrl
          : this.phoneImageUrl,
      targetType: targetType ?? this.targetType,
      targetId: targetId is _is.UuidValue? ? targetId : this.targetId,
      targetSearch: targetSearch is String? ? targetSearch : this.targetSearch,
      startDate: startDate is DateTime? ? startDate : this.startDate,
      endDate: endDate is DateTime? ? endDate : this.endDate,
      active: active ?? this.active,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByUserId: updatedByUserId is _is.UuidValue?
          ? updatedByUserId
          : this.updatedByUserId,
    );
  }
}

class StoreBannerUpdateTable extends _is.UpdateTable<StoreBannerTable> {
  StoreBannerUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_i1skkfdk.BannerPlacement, _i1skkfdk.BannerPlacement>
  placement(_i1skkfdk.BannerPlacement value) => _is.ColumnValue(
    table.placement,
    value,
  );

  _is.ColumnValue<String, String> desktopImageUrl(String? value) =>
      _is.ColumnValue(
        table.desktopImageUrl,
        value,
      );

  _is.ColumnValue<String, String> phoneImageUrl(String? value) =>
      _is.ColumnValue(
        table.phoneImageUrl,
        value,
      );

  _is.ColumnValue<_if3e8vug.StoreLinkType, _if3e8vug.StoreLinkType> targetType(
    _if3e8vug.StoreLinkType value,
  ) => _is.ColumnValue(
    table.targetType,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> targetId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.targetId,
    value,
  );

  _is.ColumnValue<String, String> targetSearch(String? value) =>
      _is.ColumnValue(
        table.targetSearch,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> startDate(DateTime? value) =>
      _is.ColumnValue(
        table.startDate,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> endDate(DateTime? value) =>
      _is.ColumnValue(
        table.endDate,
        value,
      );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
    value,
  );

  _is.ColumnValue<int, int> position(int value) => _is.ColumnValue(
    table.position,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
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

class StoreBannerTable extends _is.Table<_is.UuidValue?> {
  StoreBannerTable({super.tableRelation}) : super(tableName: 'banners') {
    updateTable = StoreBannerUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    placement = _is.ColumnEnum(
      'placement',
      this,
      _is.EnumSerialization.byName,
    );
    desktopImageUrl = _is.ColumnString(
      'desktopImageUrl',
      this,
    );
    phoneImageUrl = _is.ColumnString(
      'phoneImageUrl',
      this,
    );
    targetType = _is.ColumnEnum(
      'targetType',
      this,
      _is.EnumSerialization.byName,
    );
    targetId = _is.ColumnUuid(
      'targetId',
      this,
    );
    targetSearch = _is.ColumnString(
      'targetSearch',
      this,
    );
    startDate = _is.ColumnDateTime(
      'startDate',
      this,
    );
    endDate = _is.ColumnDateTime(
      'endDate',
      this,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
    position = _is.ColumnInt(
      'position',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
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

  late final StoreBannerUpdateTable updateTable;

  /// Para el panel y para lectores de pantalla.
  late final _is.ColumnString name;

  late final _is.ColumnEnum<_i1skkfdk.BannerPlacement> placement;

  /// Las imágenes: una subida (/images/banners/…) o una URL http(s) externa,
  /// que sirve otro sitio; sin la de escritorio no se muestra ni se puede
  /// activar.
  late final _is.ColumnString desktopImageUrl;

  late final _is.ColumnString phoneImageUrl;

  /// A dónde lleva: el id de la categoría o del producto, o el texto de la
  /// búsqueda, según targetType.
  late final _is.ColumnEnum<_if3e8vug.StoreLinkType> targetType;

  late final _is.ColumnUuid targetId;

  late final _is.ColumnString targetSearch;

  /// Los días en que sale (opcionales), como en las promociones: startDate a
  /// las 00:00 de Lima del primer día y endDate a las 00:00 del día
  /// siguiente al último (límite exclusivo).
  late final _is.ColumnDateTime startDate;

  late final _is.ColumnDateTime endDate;

  /// Apagado al crearlo: se prende con su imagen de escritorio.
  late final _is.ColumnBool active;

  /// El orden dentro de su lugar (0 primero).
  late final _is.ColumnInt position;

  late final _is.ColumnDateTime createdAt;

  /// Serverpod no tiene @updatedAt: lo actualiza quien lo modifica.
  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnUuid updatedByUserId;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    placement,
    desktopImageUrl,
    phoneImageUrl,
    targetType,
    targetId,
    targetSearch,
    startDate,
    endDate,
    active,
    position,
    createdAt,
    updatedAt,
    updatedByUserId,
  ];
}

class StoreBannerInclude extends _is.IncludeObject {
  StoreBannerInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => StoreBanner.t;
}

class StoreBannerIncludeList extends _is.IncludeList {
  StoreBannerIncludeList._({
    _is.WhereExpressionBuilder<StoreBannerTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StoreBanner.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => StoreBanner.t;
}

class StoreBannerRepository {
  const StoreBannerRepository._();

  /// Returns a list of [StoreBanner]s matching the given query parameters.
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
  Future<List<StoreBanner>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreBannerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StoreBanner>(
      where: where?.call(StoreBanner.t),
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [StoreBanner] matching the given query parameters.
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
  Future<StoreBanner?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreBannerTable>? where,
    int? offset,
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StoreBanner>(
      where: where?.call(StoreBanner.t),
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StoreBanner] by its [id] or null if no such row exists.
  Future<StoreBanner?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StoreBanner>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StoreBanner]s in the list and returns the inserted rows.
  ///
  /// The returned [StoreBanner]s will have their `id` fields set.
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
  Future<List<StoreBanner>> insert(
    _is.DatabaseSession session,
    List<StoreBanner> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StoreBanner>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StoreBanner] and returns the inserted row.
  ///
  /// The returned [StoreBanner] will have its `id` field set.
  Future<StoreBanner> insertRow(
    _is.DatabaseSession session,
    StoreBanner row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StoreBanner>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StoreBanner]s in the list and returns the resulting rows.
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
  /// The returned [StoreBanner]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoreBanner>> upsert(
    _is.DatabaseSession session,
    List<StoreBanner> rows, {
    required _is.ColumnSelections<StoreBannerTable> conflictColumns,
    _is.ColumnSelections<StoreBannerTable>? updateColumns,
    _is.WhereExpressionBuilder<StoreBannerTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StoreBanner>(
      rows,
      conflictColumns: conflictColumns(StoreBanner.t),
      updateColumns: updateColumns?.call(StoreBanner.t),
      updateWhere: updateWhere?.call(StoreBanner.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StoreBanner] and returns the resulting row.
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
  /// The returned [StoreBanner] will have its `id` field set.
  Future<StoreBanner?> upsertRow(
    _is.DatabaseSession session,
    StoreBanner row, {
    required _is.ColumnSelections<StoreBannerTable> conflictColumns,
    _is.ColumnSelections<StoreBannerTable>? updateColumns,
    _is.WhereExpressionBuilder<StoreBannerTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StoreBanner>(
      row,
      conflictColumns: conflictColumns(StoreBanner.t),
      updateColumns: updateColumns?.call(StoreBanner.t),
      updateWhere: updateWhere?.call(StoreBanner.t),
      transaction: transaction,
    );
  }

  /// Updates all [StoreBanner]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoreBanner>> update(
    _is.DatabaseSession session,
    List<StoreBanner> rows, {
    _is.ColumnSelections<StoreBannerTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StoreBanner>(
      rows,
      columns: columns?.call(StoreBanner.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StoreBanner]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StoreBanner> updateRow(
    _is.DatabaseSession session,
    StoreBanner row, {
    _is.ColumnSelections<StoreBannerTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StoreBanner>(
      row,
      columns: columns?.call(StoreBanner.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StoreBanner] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StoreBanner?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<StoreBannerUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StoreBanner>(
      id,
      columnValues: columnValues(StoreBanner.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StoreBanner]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoreBanner>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoreBannerUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StoreBannerTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StoreBanner>(
      columnValues: columnValues(StoreBanner.t.updateTable),
      where: where(StoreBanner.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StoreBanner]s in the list and returns the deleted rows.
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
  Future<List<StoreBanner>> delete(
    _is.DatabaseSession session,
    List<StoreBanner> rows, {
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StoreBanner>(
      rows,
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StoreBanner].
  Future<StoreBanner> deleteRow(
    _is.DatabaseSession session,
    StoreBanner row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StoreBanner>(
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
  Future<List<StoreBanner>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoreBannerTable> where,
    _is.OrderByBuilder<StoreBannerTable>? orderBy,
    _is.OrderByListBuilder<StoreBannerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StoreBanner>(
      where: where(StoreBanner.t),
      orderBy: orderBy?.call(StoreBanner.t),
      orderByList: orderByList?.call(StoreBanner.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreBannerTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StoreBanner>(
      where: where?.call(StoreBanner.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StoreBanner] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoreBannerTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StoreBanner>(
      where: where(StoreBanner.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
