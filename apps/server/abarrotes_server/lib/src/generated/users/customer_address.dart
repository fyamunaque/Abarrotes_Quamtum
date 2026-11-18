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
import '../users/address_kind.dart' as _ipbykopk;
import '../users/user.dart' as _iqzoui01;

/// Una dirección guardada del cliente, como en las apps de entregas: su tipo,
/// la calle y el número, el detalle, la referencia y, si la guardó estando
/// ahí, su ubicación. Una es la principal (la que el carrito elige primero).
/// Hasta 10 por cliente (`AddressBookService`).
abstract class CustomerAddress
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  CustomerAddress._({
    this.id,
    required this.userId,
    this.user,
    required this.kind,
    this.name,
    required this.line,
    this.details,
    this.reference,
    this.latitude,
    this.longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : isDefault = isDefault ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory CustomerAddress({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required _ipbykopk.AddressKind kind,
    String? name,
    required String line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CustomerAddressImpl;

  factory CustomerAddress.fromJson(Map<String, dynamic> jsonSerialization) {
    return CustomerAddress(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      kind: _ipbykopk.AddressKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      name: jsonSerialization['name'] as String?,
      line: jsonSerialization['line'] as String,
      details: jsonSerialization['details'] as String?,
      reference: jsonSerialization['reference'] as String?,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      isDefault: jsonSerialization['isDefault'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isDefault']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = CustomerAddressTable();

  static const db = CustomerAddressRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue userId;

  _iqzoui01.User? user;

  _ipbykopk.AddressKind kind;

  /// Solo en `other`: hasta 30 caracteres ("Casa de mamá").
  String? name;

  /// La calle y el número, hasta 120 caracteres.
  String line;

  /// Departamento, piso o interior, hasta 60 caracteres.
  String? details;

  /// Cómo encontrarla, hasta 120 caracteres.
  String? reference;

  /// La ubicación: las dos juntas o ninguna.
  double? latitude;

  double? longitude;

  bool isDefault;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CustomerAddress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CustomerAddress copyWith({
    _is.UuidValue? id,
    _is.UuidValue? userId,
    _iqzoui01.User? user,
    _ipbykopk.AddressKind? kind,
    String? name,
    String? line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CustomerAddress',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'kind': kind.toJson(),
      if (name != null) 'name': name,
      'line': line,
      if (details != null) 'details': details,
      if (reference != null) 'reference': reference,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CustomerAddress',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'kind': kind.toJson(),
      if (name != null) 'name': name,
      'line': line,
      if (details != null) 'details': details,
      if (reference != null) 'reference': reference,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CustomerAddressInclude include({_iqzoui01.UserInclude? user}) {
    return CustomerAddressInclude._(user: user);
  }

  static CustomerAddressIncludeList includeList({
    _is.WhereExpressionBuilder<CustomerAddressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    CustomerAddressInclude? include,
  }) {
    return CustomerAddressIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CustomerAddressImpl extends CustomerAddress {
  _CustomerAddressImpl({
    _is.UuidValue? id,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required _ipbykopk.AddressKind kind,
    String? name,
    required String line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         kind: kind,
         name: name,
         line: line,
         details: details,
         reference: reference,
         latitude: latitude,
         longitude: longitude,
         isDefault: isDefault,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CustomerAddress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CustomerAddress copyWith({
    Object? id = _Undefined,
    _is.UuidValue? userId,
    Object? user = _Undefined,
    _ipbykopk.AddressKind? kind,
    Object? name = _Undefined,
    String? line,
    Object? details = _Undefined,
    Object? reference = _Undefined,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerAddress(
      id: id is _is.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      kind: kind ?? this.kind,
      name: name is String? ? name : this.name,
      line: line ?? this.line,
      details: details is String? ? details : this.details,
      reference: reference is String? ? reference : this.reference,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CustomerAddressUpdateTable extends _is.UpdateTable<CustomerAddressTable> {
  CustomerAddressUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<_ipbykopk.AddressKind, _ipbykopk.AddressKind> kind(
    _ipbykopk.AddressKind value,
  ) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<String, String> name(String? value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> line(String value) => _is.ColumnValue(
    table.line,
    value,
  );

  _is.ColumnValue<String, String> details(String? value) => _is.ColumnValue(
    table.details,
    value,
  );

  _is.ColumnValue<String, String> reference(String? value) => _is.ColumnValue(
    table.reference,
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

  _is.ColumnValue<bool, bool> isDefault(bool value) => _is.ColumnValue(
    table.isDefault,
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
}

class CustomerAddressTable extends _is.Table<_is.UuidValue?> {
  CustomerAddressTable({super.tableRelation})
    : super(tableName: 'customer_addresses') {
    updateTable = CustomerAddressUpdateTable(this);
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    kind = _is.ColumnEnum(
      'kind',
      this,
      _is.EnumSerialization.byName,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    line = _is.ColumnString(
      'line',
      this,
    );
    details = _is.ColumnString(
      'details',
      this,
    );
    reference = _is.ColumnString(
      'reference',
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
    isDefault = _is.ColumnBool(
      'isDefault',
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
  }

  late final CustomerAddressUpdateTable updateTable;

  late final _is.ColumnUuid userId;

  _iqzoui01.UserTable? _user;

  late final _is.ColumnEnum<_ipbykopk.AddressKind> kind;

  /// Solo en `other`: hasta 30 caracteres ("Casa de mamá").
  late final _is.ColumnString name;

  /// La calle y el número, hasta 120 caracteres.
  late final _is.ColumnString line;

  /// Departamento, piso o interior, hasta 60 caracteres.
  late final _is.ColumnString details;

  /// Cómo encontrarla, hasta 120 caracteres.
  late final _is.ColumnString reference;

  /// La ubicación: las dos juntas o ninguna.
  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnBool isDefault;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  _iqzoui01.UserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: CustomerAddress.t.userId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    kind,
    name,
    line,
    details,
    reference,
    latitude,
    longitude,
    isDefault,
    createdAt,
    updatedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'user') {
      return user;
    }
    return null;
  }
}

class CustomerAddressInclude extends _is.IncludeObject {
  CustomerAddressInclude._({_iqzoui01.UserInclude? user}) {
    _user = user;
  }

  _iqzoui01.UserInclude? _user;

  @override
  Map<String, _is.Include?> get includes => {'user': _user};

  @override
  _is.Table<_is.UuidValue?> get table => CustomerAddress.t;
}

class CustomerAddressIncludeList extends _is.IncludeList {
  CustomerAddressIncludeList._({
    _is.WhereExpressionBuilder<CustomerAddressTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CustomerAddress.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => CustomerAddress.t;
}

class CustomerAddressRepository {
  const CustomerAddressRepository._();

  final attachRow = const CustomerAddressAttachRowRepository._();

  /// Returns a list of [CustomerAddress]s matching the given query parameters.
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
  Future<List<CustomerAddress>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CustomerAddressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    _is.Transaction? transaction,
    CustomerAddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CustomerAddress>(
      where: where?.call(CustomerAddress.t),
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CustomerAddress] matching the given query parameters.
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
  Future<CustomerAddress?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CustomerAddressTable>? where,
    int? offset,
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    _is.Transaction? transaction,
    CustomerAddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CustomerAddress>(
      where: where?.call(CustomerAddress.t),
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CustomerAddress] by its [id] or null if no such row exists.
  Future<CustomerAddress?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    CustomerAddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CustomerAddress>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CustomerAddress]s in the list and returns the inserted rows.
  ///
  /// The returned [CustomerAddress]s will have their `id` fields set.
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
  Future<List<CustomerAddress>> insert(
    _is.DatabaseSession session,
    List<CustomerAddress> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CustomerAddress>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CustomerAddress] and returns the inserted row.
  ///
  /// The returned [CustomerAddress] will have its `id` field set.
  Future<CustomerAddress> insertRow(
    _is.DatabaseSession session,
    CustomerAddress row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CustomerAddress>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CustomerAddress]s in the list and returns the resulting rows.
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
  /// The returned [CustomerAddress]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CustomerAddress>> upsert(
    _is.DatabaseSession session,
    List<CustomerAddress> rows, {
    required _is.ColumnSelections<CustomerAddressTable> conflictColumns,
    _is.ColumnSelections<CustomerAddressTable>? updateColumns,
    _is.WhereExpressionBuilder<CustomerAddressTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CustomerAddress>(
      rows,
      conflictColumns: conflictColumns(CustomerAddress.t),
      updateColumns: updateColumns?.call(CustomerAddress.t),
      updateWhere: updateWhere?.call(CustomerAddress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CustomerAddress] and returns the resulting row.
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
  /// The returned [CustomerAddress] will have its `id` field set.
  Future<CustomerAddress?> upsertRow(
    _is.DatabaseSession session,
    CustomerAddress row, {
    required _is.ColumnSelections<CustomerAddressTable> conflictColumns,
    _is.ColumnSelections<CustomerAddressTable>? updateColumns,
    _is.WhereExpressionBuilder<CustomerAddressTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CustomerAddress>(
      row,
      conflictColumns: conflictColumns(CustomerAddress.t),
      updateColumns: updateColumns?.call(CustomerAddress.t),
      updateWhere: updateWhere?.call(CustomerAddress.t),
      transaction: transaction,
    );
  }

  /// Updates all [CustomerAddress]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CustomerAddress>> update(
    _is.DatabaseSession session,
    List<CustomerAddress> rows, {
    _is.ColumnSelections<CustomerAddressTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CustomerAddress>(
      rows,
      columns: columns?.call(CustomerAddress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CustomerAddress]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CustomerAddress> updateRow(
    _is.DatabaseSession session,
    CustomerAddress row, {
    _is.ColumnSelections<CustomerAddressTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CustomerAddress>(
      row,
      columns: columns?.call(CustomerAddress.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CustomerAddress] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CustomerAddress?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<CustomerAddressUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CustomerAddress>(
      id,
      columnValues: columnValues(CustomerAddress.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CustomerAddress]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CustomerAddress>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CustomerAddressUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CustomerAddressTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CustomerAddress>(
      columnValues: columnValues(CustomerAddress.t.updateTable),
      where: where(CustomerAddress.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CustomerAddress]s in the list and returns the deleted rows.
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
  Future<List<CustomerAddress>> delete(
    _is.DatabaseSession session,
    List<CustomerAddress> rows, {
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CustomerAddress>(
      rows,
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CustomerAddress].
  Future<CustomerAddress> deleteRow(
    _is.DatabaseSession session,
    CustomerAddress row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CustomerAddress>(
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
  Future<List<CustomerAddress>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CustomerAddressTable> where,
    _is.OrderByBuilder<CustomerAddressTable>? orderBy,
    _is.OrderByListBuilder<CustomerAddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CustomerAddress>(
      where: where(CustomerAddress.t),
      orderBy: orderBy?.call(CustomerAddress.t),
      orderByList: orderByList?.call(CustomerAddress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CustomerAddressTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CustomerAddress>(
      where: where?.call(CustomerAddress.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CustomerAddress] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CustomerAddressTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CustomerAddress>(
      where: where(CustomerAddress.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CustomerAddressAttachRowRepository {
  const CustomerAddressAttachRowRepository._();

  /// Creates a relation between the given [CustomerAddress] and [User]
  /// by setting the [CustomerAddress]'s foreign key `userId` to refer to the [User].
  Future<void> user(
    _is.DatabaseSession session,
    CustomerAddress customerAddress,
    _iqzoui01.User user, {
    _is.Transaction? transaction,
  }) async {
    if (customerAddress.id == null) {
      throw ArgumentError.notNull('customerAddress.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $customerAddress = customerAddress.copyWith(userId: user.id);
    await session.db.updateRow<CustomerAddress>(
      $customerAddress,
      columns: [CustomerAddress.t.userId],
      transaction: transaction,
    );
  }
}
