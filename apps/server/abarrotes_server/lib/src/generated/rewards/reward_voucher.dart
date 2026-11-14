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
import '../rewards/reward_item.dart' as _im53pfvo;
import '../rewards/reward_item_type.dart' as _i5j0a435;
import '../rewards/reward_voucher_status.dart' as _irct4lfv;
import '../users/user.dart' as _iqzoui01;

/// Un vale: lo que deja canjear un premio. Guarda una copia del premio
/// (editarlo no cambia los vales ya dados) y su estado.
abstract class RewardVoucher
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardVoucher._({
    this.id,
    required this.code,
    required this.userId,
    this.user,
    required this.itemId,
    this.item,
    required this.name,
    required this.type,
    this.amountCents,
    this.percent,
    this.maxDiscountCents,
    this.minPurchaseCents,
    this.productId,
    this.quantity,
    required this.pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    required this.expiresAt,
    this.orderId,
    this.usedAt,
    this.deliveredByEmail,
    this.cancelReason,
  }) : status = status ?? _irct4lfv.RewardVoucherStatus.available,
       createdAt = createdAt ?? DateTime.now();

  factory RewardVoucher({
    _is.UuidValue? id,
    required String code,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required _is.UuidValue itemId,
    _im53pfvo.RewardItem? item,
    required String name,
    required _i5j0a435.RewardItemType type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    int? quantity,
    required int pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    required DateTime expiresAt,
    _is.UuidValue? orderId,
    DateTime? usedAt,
    String? deliveredByEmail,
    String? cancelReason,
  }) = _RewardVoucherImpl;

  factory RewardVoucher.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardVoucher(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      code: jsonSerialization['code'] as String,
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      itemId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['itemId']),
      item: jsonSerialization['item'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_im53pfvo.RewardItem>(
              jsonSerialization['item'],
            ),
      name: jsonSerialization['name'] as String,
      type: _i5j0a435.RewardItemType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      amountCents: jsonSerialization['amountCents'] as int?,
      percent: jsonSerialization['percent'] as int?,
      maxDiscountCents: jsonSerialization['maxDiscountCents'] as int?,
      minPurchaseCents: jsonSerialization['minPurchaseCents'] as int?,
      productId: jsonSerialization['productId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['productId']),
      quantity: jsonSerialization['quantity'] as int?,
      pointsSpent: jsonSerialization['pointsSpent'] as int,
      status: jsonSerialization['status'] == null
          ? null
          : _irct4lfv.RewardVoucherStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      orderId: jsonSerialization['orderId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['orderId']),
      usedAt: jsonSerialization['usedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['usedAt']),
      deliveredByEmail: jsonSerialization['deliveredByEmail'] as String?,
      cancelReason: jsonSerialization['cancelReason'] as String?,
    );
  }

  static final t = RewardVoucherTable();

  static const db = RewardVoucherRepository._();

  @override
  _is.UuidValue? id;

  /// 8 caracteres sin 0/O/1/I: el cliente lo muestra en la tienda.
  String code;

  _is.UuidValue userId;

  _iqzoui01.User? user;

  _is.UuidValue itemId;

  _im53pfvo.RewardItem? item;

  /// La copia del premio al canjearlo.
  String name;

  _i5j0a435.RewardItemType type;

  int? amountCents;

  int? percent;

  int? maxDiscountCents;

  int? minPurchaseCents;

  /// El producto gratis (sin relación: es una copia; si ya no existe, el
  /// vale no se aplica).
  _is.UuidValue? productId;

  int? quantity;

  int pointsSpent;

  _irct4lfv.RewardVoucherStatus status;

  DateTime createdAt;

  DateTime expiresAt;

  /// El pedido que lo usó (sin relación: pedidos no depende de recompensas).
  _is.UuidValue? orderId;

  DateTime? usedAt;

  /// Quién entregó el premio en la tienda.
  String? deliveredByEmail;

  /// Por qué lo anuló el personal.
  String? cancelReason;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardVoucher]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardVoucher copyWith({
    _is.UuidValue? id,
    String? code,
    _is.UuidValue? userId,
    _iqzoui01.User? user,
    _is.UuidValue? itemId,
    _im53pfvo.RewardItem? item,
    String? name,
    _i5j0a435.RewardItemType? type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    int? quantity,
    int? pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    _is.UuidValue? orderId,
    DateTime? usedAt,
    String? deliveredByEmail,
    String? cancelReason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardVoucher',
      if (id != null) 'id': id?.toJson(),
      'code': code,
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'itemId': itemId.toJson(),
      if (item != null) 'item': item?.toJson(),
      'name': name,
      'type': type.toJson(),
      if (amountCents != null) 'amountCents': amountCents,
      if (percent != null) 'percent': percent,
      if (maxDiscountCents != null) 'maxDiscountCents': maxDiscountCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (quantity != null) 'quantity': quantity,
      'pointsSpent': pointsSpent,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (usedAt != null) 'usedAt': usedAt?.toJson(),
      if (deliveredByEmail != null) 'deliveredByEmail': deliveredByEmail,
      if (cancelReason != null) 'cancelReason': cancelReason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardVoucher',
      if (id != null) 'id': id?.toJson(),
      'code': code,
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'itemId': itemId.toJson(),
      if (item != null) 'item': item?.toJsonForProtocol(),
      'name': name,
      'type': type.toJson(),
      if (amountCents != null) 'amountCents': amountCents,
      if (percent != null) 'percent': percent,
      if (maxDiscountCents != null) 'maxDiscountCents': maxDiscountCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (quantity != null) 'quantity': quantity,
      'pointsSpent': pointsSpent,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (usedAt != null) 'usedAt': usedAt?.toJson(),
      if (deliveredByEmail != null) 'deliveredByEmail': deliveredByEmail,
      if (cancelReason != null) 'cancelReason': cancelReason,
    };
  }

  static RewardVoucherInclude include({
    _iqzoui01.UserInclude? user,
    _im53pfvo.RewardItemInclude? item,
  }) {
    return RewardVoucherInclude._(
      user: user,
      item: item,
    );
  }

  static RewardVoucherIncludeList includeList({
    _is.WhereExpressionBuilder<RewardVoucherTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    RewardVoucherInclude? include,
  }) {
    return RewardVoucherIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardVoucherImpl extends RewardVoucher {
  _RewardVoucherImpl({
    _is.UuidValue? id,
    required String code,
    required _is.UuidValue userId,
    _iqzoui01.User? user,
    required _is.UuidValue itemId,
    _im53pfvo.RewardItem? item,
    required String name,
    required _i5j0a435.RewardItemType type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    int? quantity,
    required int pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    required DateTime expiresAt,
    _is.UuidValue? orderId,
    DateTime? usedAt,
    String? deliveredByEmail,
    String? cancelReason,
  }) : super._(
         id: id,
         code: code,
         userId: userId,
         user: user,
         itemId: itemId,
         item: item,
         name: name,
         type: type,
         amountCents: amountCents,
         percent: percent,
         maxDiscountCents: maxDiscountCents,
         minPurchaseCents: minPurchaseCents,
         productId: productId,
         quantity: quantity,
         pointsSpent: pointsSpent,
         status: status,
         createdAt: createdAt,
         expiresAt: expiresAt,
         orderId: orderId,
         usedAt: usedAt,
         deliveredByEmail: deliveredByEmail,
         cancelReason: cancelReason,
       );

  /// Returns a shallow copy of this [RewardVoucher]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardVoucher copyWith({
    Object? id = _Undefined,
    String? code,
    _is.UuidValue? userId,
    Object? user = _Undefined,
    _is.UuidValue? itemId,
    Object? item = _Undefined,
    String? name,
    _i5j0a435.RewardItemType? type,
    Object? amountCents = _Undefined,
    Object? percent = _Undefined,
    Object? maxDiscountCents = _Undefined,
    Object? minPurchaseCents = _Undefined,
    Object? productId = _Undefined,
    Object? quantity = _Undefined,
    int? pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    Object? orderId = _Undefined,
    Object? usedAt = _Undefined,
    Object? deliveredByEmail = _Undefined,
    Object? cancelReason = _Undefined,
  }) {
    return RewardVoucher(
      id: id is _is.UuidValue? ? id : this.id,
      code: code ?? this.code,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      itemId: itemId ?? this.itemId,
      item: item is _im53pfvo.RewardItem? ? item : this.item?.copyWith(),
      name: name ?? this.name,
      type: type ?? this.type,
      amountCents: amountCents is int? ? amountCents : this.amountCents,
      percent: percent is int? ? percent : this.percent,
      maxDiscountCents: maxDiscountCents is int?
          ? maxDiscountCents
          : this.maxDiscountCents,
      minPurchaseCents: minPurchaseCents is int?
          ? minPurchaseCents
          : this.minPurchaseCents,
      productId: productId is _is.UuidValue? ? productId : this.productId,
      quantity: quantity is int? ? quantity : this.quantity,
      pointsSpent: pointsSpent ?? this.pointsSpent,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      orderId: orderId is _is.UuidValue? ? orderId : this.orderId,
      usedAt: usedAt is DateTime? ? usedAt : this.usedAt,
      deliveredByEmail: deliveredByEmail is String?
          ? deliveredByEmail
          : this.deliveredByEmail,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
    );
  }
}

class RewardVoucherUpdateTable extends _is.UpdateTable<RewardVoucherTable> {
  RewardVoucherUpdateTable(super.table);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> itemId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.itemId,
        value,
      );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_i5j0a435.RewardItemType, _i5j0a435.RewardItemType> type(
    _i5j0a435.RewardItemType value,
  ) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<int, int> amountCents(int? value) => _is.ColumnValue(
    table.amountCents,
    value,
  );

  _is.ColumnValue<int, int> percent(int? value) => _is.ColumnValue(
    table.percent,
    value,
  );

  _is.ColumnValue<int, int> maxDiscountCents(int? value) => _is.ColumnValue(
    table.maxDiscountCents,
    value,
  );

  _is.ColumnValue<int, int> minPurchaseCents(int? value) => _is.ColumnValue(
    table.minPurchaseCents,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> productId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.productId,
    value,
  );

  _is.ColumnValue<int, int> quantity(int? value) => _is.ColumnValue(
    table.quantity,
    value,
  );

  _is.ColumnValue<int, int> pointsSpent(int value) => _is.ColumnValue(
    table.pointsSpent,
    value,
  );

  _is.ColumnValue<_irct4lfv.RewardVoucherStatus, _irct4lfv.RewardVoucherStatus>
  status(_irct4lfv.RewardVoucherStatus value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> orderId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.orderId,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> usedAt(DateTime? value) =>
      _is.ColumnValue(
        table.usedAt,
        value,
      );

  _is.ColumnValue<String, String> deliveredByEmail(String? value) =>
      _is.ColumnValue(
        table.deliveredByEmail,
        value,
      );

  _is.ColumnValue<String, String> cancelReason(String? value) =>
      _is.ColumnValue(
        table.cancelReason,
        value,
      );
}

class RewardVoucherTable extends _is.Table<_is.UuidValue?> {
  RewardVoucherTable({super.tableRelation})
    : super(tableName: 'reward_vouchers') {
    updateTable = RewardVoucherUpdateTable(this);
    code = _is.ColumnString(
      'code',
      this,
    );
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    itemId = _is.ColumnUuid(
      'itemId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    type = _is.ColumnEnum(
      'type',
      this,
      _is.EnumSerialization.byName,
    );
    amountCents = _is.ColumnInt(
      'amountCents',
      this,
    );
    percent = _is.ColumnInt(
      'percent',
      this,
    );
    maxDiscountCents = _is.ColumnInt(
      'maxDiscountCents',
      this,
    );
    minPurchaseCents = _is.ColumnInt(
      'minPurchaseCents',
      this,
    );
    productId = _is.ColumnUuid(
      'productId',
      this,
    );
    quantity = _is.ColumnInt(
      'quantity',
      this,
    );
    pointsSpent = _is.ColumnInt(
      'pointsSpent',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    orderId = _is.ColumnUuid(
      'orderId',
      this,
    );
    usedAt = _is.ColumnDateTime(
      'usedAt',
      this,
    );
    deliveredByEmail = _is.ColumnString(
      'deliveredByEmail',
      this,
    );
    cancelReason = _is.ColumnString(
      'cancelReason',
      this,
    );
  }

  late final RewardVoucherUpdateTable updateTable;

  /// 8 caracteres sin 0/O/1/I: el cliente lo muestra en la tienda.
  late final _is.ColumnString code;

  late final _is.ColumnUuid userId;

  _iqzoui01.UserTable? _user;

  late final _is.ColumnUuid itemId;

  _im53pfvo.RewardItemTable? _item;

  /// La copia del premio al canjearlo.
  late final _is.ColumnString name;

  late final _is.ColumnEnum<_i5j0a435.RewardItemType> type;

  late final _is.ColumnInt amountCents;

  late final _is.ColumnInt percent;

  late final _is.ColumnInt maxDiscountCents;

  late final _is.ColumnInt minPurchaseCents;

  /// El producto gratis (sin relación: es una copia; si ya no existe, el
  /// vale no se aplica).
  late final _is.ColumnUuid productId;

  late final _is.ColumnInt quantity;

  late final _is.ColumnInt pointsSpent;

  late final _is.ColumnEnum<_irct4lfv.RewardVoucherStatus> status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime expiresAt;

  /// El pedido que lo usó (sin relación: pedidos no depende de recompensas).
  late final _is.ColumnUuid orderId;

  late final _is.ColumnDateTime usedAt;

  /// Quién entregó el premio en la tienda.
  late final _is.ColumnString deliveredByEmail;

  /// Por qué lo anuló el personal.
  late final _is.ColumnString cancelReason;

  _iqzoui01.UserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: RewardVoucher.t.userId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  _im53pfvo.RewardItemTable get item {
    if (_item != null) return _item!;
    _item = _is.createRelationTable(
      relationFieldName: 'item',
      field: RewardVoucher.t.itemId,
      foreignField: _im53pfvo.RewardItem.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _im53pfvo.RewardItemTable(tableRelation: foreignTableRelation),
    );
    return _item!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    code,
    userId,
    itemId,
    name,
    type,
    amountCents,
    percent,
    maxDiscountCents,
    minPurchaseCents,
    productId,
    quantity,
    pointsSpent,
    status,
    createdAt,
    expiresAt,
    orderId,
    usedAt,
    deliveredByEmail,
    cancelReason,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'user') {
      return user;
    }
    if (relationField == 'item') {
      return item;
    }
    return null;
  }
}

class RewardVoucherInclude extends _is.IncludeObject {
  RewardVoucherInclude._({
    _iqzoui01.UserInclude? user,
    _im53pfvo.RewardItemInclude? item,
  }) {
    _user = user;
    _item = item;
  }

  _iqzoui01.UserInclude? _user;

  _im53pfvo.RewardItemInclude? _item;

  @override
  Map<String, _is.Include?> get includes => {
    'user': _user,
    'item': _item,
  };

  @override
  _is.Table<_is.UuidValue?> get table => RewardVoucher.t;
}

class RewardVoucherIncludeList extends _is.IncludeList {
  RewardVoucherIncludeList._({
    _is.WhereExpressionBuilder<RewardVoucherTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardVoucher.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardVoucher.t;
}

class RewardVoucherRepository {
  const RewardVoucherRepository._();

  final attachRow = const RewardVoucherAttachRowRepository._();

  /// Returns a list of [RewardVoucher]s matching the given query parameters.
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
  Future<List<RewardVoucher>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardVoucherTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    _is.Transaction? transaction,
    RewardVoucherInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardVoucher>(
      where: where?.call(RewardVoucher.t),
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardVoucher] matching the given query parameters.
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
  Future<RewardVoucher?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardVoucherTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    _is.Transaction? transaction,
    RewardVoucherInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardVoucher>(
      where: where?.call(RewardVoucher.t),
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardVoucher] by its [id] or null if no such row exists.
  Future<RewardVoucher?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardVoucherInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardVoucher>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardVoucher]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardVoucher]s will have their `id` fields set.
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
  Future<List<RewardVoucher>> insert(
    _is.DatabaseSession session,
    List<RewardVoucher> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardVoucher>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardVoucher] and returns the inserted row.
  ///
  /// The returned [RewardVoucher] will have its `id` field set.
  Future<RewardVoucher> insertRow(
    _is.DatabaseSession session,
    RewardVoucher row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardVoucher>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardVoucher]s in the list and returns the resulting rows.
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
  /// The returned [RewardVoucher]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardVoucher>> upsert(
    _is.DatabaseSession session,
    List<RewardVoucher> rows, {
    required _is.ColumnSelections<RewardVoucherTable> conflictColumns,
    _is.ColumnSelections<RewardVoucherTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardVoucherTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardVoucher>(
      rows,
      conflictColumns: conflictColumns(RewardVoucher.t),
      updateColumns: updateColumns?.call(RewardVoucher.t),
      updateWhere: updateWhere?.call(RewardVoucher.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardVoucher] and returns the resulting row.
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
  /// The returned [RewardVoucher] will have its `id` field set.
  Future<RewardVoucher?> upsertRow(
    _is.DatabaseSession session,
    RewardVoucher row, {
    required _is.ColumnSelections<RewardVoucherTable> conflictColumns,
    _is.ColumnSelections<RewardVoucherTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardVoucherTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardVoucher>(
      row,
      conflictColumns: conflictColumns(RewardVoucher.t),
      updateColumns: updateColumns?.call(RewardVoucher.t),
      updateWhere: updateWhere?.call(RewardVoucher.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardVoucher]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardVoucher>> update(
    _is.DatabaseSession session,
    List<RewardVoucher> rows, {
    _is.ColumnSelections<RewardVoucherTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardVoucher>(
      rows,
      columns: columns?.call(RewardVoucher.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardVoucher]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardVoucher> updateRow(
    _is.DatabaseSession session,
    RewardVoucher row, {
    _is.ColumnSelections<RewardVoucherTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardVoucher>(
      row,
      columns: columns?.call(RewardVoucher.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardVoucher] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardVoucher?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardVoucherUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardVoucher>(
      id,
      columnValues: columnValues(RewardVoucher.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardVoucher]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardVoucher>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardVoucherUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardVoucherTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardVoucher>(
      columnValues: columnValues(RewardVoucher.t.updateTable),
      where: where(RewardVoucher.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardVoucher]s in the list and returns the deleted rows.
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
  Future<List<RewardVoucher>> delete(
    _is.DatabaseSession session,
    List<RewardVoucher> rows, {
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardVoucher>(
      rows,
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardVoucher].
  Future<RewardVoucher> deleteRow(
    _is.DatabaseSession session,
    RewardVoucher row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardVoucher>(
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
  Future<List<RewardVoucher>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardVoucherTable> where,
    _is.OrderByBuilder<RewardVoucherTable>? orderBy,
    _is.OrderByListBuilder<RewardVoucherTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardVoucher>(
      where: where(RewardVoucher.t),
      orderBy: orderBy?.call(RewardVoucher.t),
      orderByList: orderByList?.call(RewardVoucher.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardVoucherTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardVoucher>(
      where: where?.call(RewardVoucher.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardVoucher] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardVoucherTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardVoucher>(
      where: where(RewardVoucher.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardVoucherAttachRowRepository {
  const RewardVoucherAttachRowRepository._();

  /// Creates a relation between the given [RewardVoucher] and [User]
  /// by setting the [RewardVoucher]'s foreign key `userId` to refer to the [User].
  Future<void> user(
    _is.DatabaseSession session,
    RewardVoucher rewardVoucher,
    _iqzoui01.User user, {
    _is.Transaction? transaction,
  }) async {
    if (rewardVoucher.id == null) {
      throw ArgumentError.notNull('rewardVoucher.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $rewardVoucher = rewardVoucher.copyWith(userId: user.id);
    await session.db.updateRow<RewardVoucher>(
      $rewardVoucher,
      columns: [RewardVoucher.t.userId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RewardVoucher] and [RewardItem]
  /// by setting the [RewardVoucher]'s foreign key `itemId` to refer to the [RewardItem].
  Future<void> item(
    _is.DatabaseSession session,
    RewardVoucher rewardVoucher,
    _im53pfvo.RewardItem item, {
    _is.Transaction? transaction,
  }) async {
    if (rewardVoucher.id == null) {
      throw ArgumentError.notNull('rewardVoucher.id');
    }
    if (item.id == null) {
      throw ArgumentError.notNull('item.id');
    }

    var $rewardVoucher = rewardVoucher.copyWith(itemId: item.id);
    await session.db.updateRow<RewardVoucher>(
      $rewardVoucher,
      columns: [RewardVoucher.t.itemId],
      transaction: transaction,
    );
  }
}
