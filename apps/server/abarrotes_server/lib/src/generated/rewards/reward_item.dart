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
import '../products/product.dart' as _iubf72bi;
import '../rewards/reward_item_type.dart' as _i5j0a435;

/// Un premio del catálogo: lo que se canjea con puntos. Cada tipo usa sus
/// campos (ver RewardItemType); las fechas son días de la tienda
/// (America/Lima), como las reglas: [inicio 00:00, día siguiente al fin 00:00).
abstract class RewardItem
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardItem._({
    this.id,
    required this.name,
    this.description,
    this.imageUrl,
    required this.type,
    required this.pointsCost,
    bool? active,
    this.startDate,
    this.endDate,
    this.amountCents,
    this.percent,
    this.maxDiscountCents,
    this.minPurchaseCents,
    this.productId,
    this.product,
    this.quantity,
    this.stock,
    this.perCustomerLimit,
    bool? vipOnly,
    required this.voucherValidityDays,
    DateTime? createdAt,
  }) : active = active ?? true,
       vipOnly = vipOnly ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory RewardItem({
    _is.UuidValue? id,
    required String name,
    String? description,
    String? imageUrl,
    required _i5j0a435.RewardItemType type,
    required int pointsCost,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    int? quantity,
    int? stock,
    int? perCustomerLimit,
    bool? vipOnly,
    required int voucherValidityDays,
    DateTime? createdAt,
  }) = _RewardItemImpl;

  factory RewardItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardItem(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      imageUrl: jsonSerialization['imageUrl'] as String?,
      type: _i5j0a435.RewardItemType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      pointsCost: jsonSerialization['pointsCost'] as int,
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      amountCents: jsonSerialization['amountCents'] as int?,
      percent: jsonSerialization['percent'] as int?,
      maxDiscountCents: jsonSerialization['maxDiscountCents'] as int?,
      minPurchaseCents: jsonSerialization['minPurchaseCents'] as int?,
      productId: jsonSerialization['productId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['productId']),
      product: jsonSerialization['product'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iubf72bi.Product>(
              jsonSerialization['product'],
            ),
      quantity: jsonSerialization['quantity'] as int?,
      stock: jsonSerialization['stock'] as int?,
      perCustomerLimit: jsonSerialization['perCustomerLimit'] as int?,
      vipOnly: jsonSerialization['vipOnly'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['vipOnly']),
      voucherValidityDays: jsonSerialization['voucherValidityDays'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RewardItemTable();

  static const db = RewardItemRepository._();

  @override
  _is.UuidValue? id;

  /// Hasta 60 caracteres.
  String name;

  /// Hasta 200 caracteres.
  String? description;

  /// La foto, subida con `PUT /rewards/items/:id/image`
  /// (`/images/rewards/<id>/<archivo>.jpg`) o una URL.
  String? imageUrl;

  _i5j0a435.RewardItemType type;

  /// De 1 a 1 000 000.
  int pointsCost;

  bool active;

  DateTime? startDate;

  DateTime? endDate;

  /// discountFixed: cuánto descuenta, en céntimos.
  int? amountCents;

  /// discountPercent: de 1 a 100, y el tope opcional en céntimos.
  int? percent;

  int? maxDiscountCents;

  /// Los descuentos: la compra mínima opcional (después de las promociones).
  int? minPurchaseCents;

  _is.UuidValue? productId;

  /// freeProduct: qué producto y cuántos (de 1 a 20).
  _iubf72bi.Product? product;

  int? quantity;

  /// Cuántos vales quedan por dar; sin valor, sin límite.
  int? stock;

  /// Cuántos vales de este premio puede tener un cliente (sin contar los
  /// anulados); sin valor, sin límite.
  int? perCustomerLimit;

  /// Solo para clientes VIP activos.
  bool vipOnly;

  /// Días de vigencia del vale desde el canje (de 1 a 365).
  int voucherValidityDays;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardItem copyWith({
    _is.UuidValue? id,
    String? name,
    String? description,
    String? imageUrl,
    _i5j0a435.RewardItemType? type,
    int? pointsCost,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    int? quantity,
    int? stock,
    int? perCustomerLimit,
    bool? vipOnly,
    int? voucherValidityDays,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'type': type.toJson(),
      'pointsCost': pointsCost,
      'active': active,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      if (amountCents != null) 'amountCents': amountCents,
      if (percent != null) 'percent': percent,
      if (maxDiscountCents != null) 'maxDiscountCents': maxDiscountCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (product != null) 'product': product?.toJson(),
      if (quantity != null) 'quantity': quantity,
      if (stock != null) 'stock': stock,
      if (perCustomerLimit != null) 'perCustomerLimit': perCustomerLimit,
      'vipOnly': vipOnly,
      'voucherValidityDays': voucherValidityDays,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'type': type.toJson(),
      'pointsCost': pointsCost,
      'active': active,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      if (amountCents != null) 'amountCents': amountCents,
      if (percent != null) 'percent': percent,
      if (maxDiscountCents != null) 'maxDiscountCents': maxDiscountCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (product != null) 'product': product?.toJsonForProtocol(),
      if (quantity != null) 'quantity': quantity,
      if (stock != null) 'stock': stock,
      if (perCustomerLimit != null) 'perCustomerLimit': perCustomerLimit,
      'vipOnly': vipOnly,
      'voucherValidityDays': voucherValidityDays,
      'createdAt': createdAt.toJson(),
    };
  }

  static RewardItemInclude include({_iubf72bi.ProductInclude? product}) {
    return RewardItemInclude._(product: product);
  }

  static RewardItemIncludeList includeList({
    _is.WhereExpressionBuilder<RewardItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    RewardItemInclude? include,
  }) {
    return RewardItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardItemImpl extends RewardItem {
  _RewardItemImpl({
    _is.UuidValue? id,
    required String name,
    String? description,
    String? imageUrl,
    required _i5j0a435.RewardItemType type,
    required int pointsCost,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    int? quantity,
    int? stock,
    int? perCustomerLimit,
    bool? vipOnly,
    required int voucherValidityDays,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         description: description,
         imageUrl: imageUrl,
         type: type,
         pointsCost: pointsCost,
         active: active,
         startDate: startDate,
         endDate: endDate,
         amountCents: amountCents,
         percent: percent,
         maxDiscountCents: maxDiscountCents,
         minPurchaseCents: minPurchaseCents,
         productId: productId,
         product: product,
         quantity: quantity,
         stock: stock,
         perCustomerLimit: perCustomerLimit,
         vipOnly: vipOnly,
         voucherValidityDays: voucherValidityDays,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardItem copyWith({
    Object? id = _Undefined,
    String? name,
    Object? description = _Undefined,
    Object? imageUrl = _Undefined,
    _i5j0a435.RewardItemType? type,
    int? pointsCost,
    bool? active,
    Object? startDate = _Undefined,
    Object? endDate = _Undefined,
    Object? amountCents = _Undefined,
    Object? percent = _Undefined,
    Object? maxDiscountCents = _Undefined,
    Object? minPurchaseCents = _Undefined,
    Object? productId = _Undefined,
    Object? product = _Undefined,
    Object? quantity = _Undefined,
    Object? stock = _Undefined,
    Object? perCustomerLimit = _Undefined,
    bool? vipOnly,
    int? voucherValidityDays,
    DateTime? createdAt,
  }) {
    return RewardItem(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      type: type ?? this.type,
      pointsCost: pointsCost ?? this.pointsCost,
      active: active ?? this.active,
      startDate: startDate is DateTime? ? startDate : this.startDate,
      endDate: endDate is DateTime? ? endDate : this.endDate,
      amountCents: amountCents is int? ? amountCents : this.amountCents,
      percent: percent is int? ? percent : this.percent,
      maxDiscountCents: maxDiscountCents is int?
          ? maxDiscountCents
          : this.maxDiscountCents,
      minPurchaseCents: minPurchaseCents is int?
          ? minPurchaseCents
          : this.minPurchaseCents,
      productId: productId is _is.UuidValue? ? productId : this.productId,
      product: product is _iubf72bi.Product?
          ? product
          : this.product?.copyWith(),
      quantity: quantity is int? ? quantity : this.quantity,
      stock: stock is int? ? stock : this.stock,
      perCustomerLimit: perCustomerLimit is int?
          ? perCustomerLimit
          : this.perCustomerLimit,
      vipOnly: vipOnly ?? this.vipOnly,
      voucherValidityDays: voucherValidityDays ?? this.voucherValidityDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RewardItemUpdateTable extends _is.UpdateTable<RewardItemTable> {
  RewardItemUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> imageUrl(String? value) => _is.ColumnValue(
    table.imageUrl,
    value,
  );

  _is.ColumnValue<_i5j0a435.RewardItemType, _i5j0a435.RewardItemType> type(
    _i5j0a435.RewardItemType value,
  ) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<int, int> pointsCost(int value) => _is.ColumnValue(
    table.pointsCost,
    value,
  );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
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

  _is.ColumnValue<int, int> stock(int? value) => _is.ColumnValue(
    table.stock,
    value,
  );

  _is.ColumnValue<int, int> perCustomerLimit(int? value) => _is.ColumnValue(
    table.perCustomerLimit,
    value,
  );

  _is.ColumnValue<bool, bool> vipOnly(bool value) => _is.ColumnValue(
    table.vipOnly,
    value,
  );

  _is.ColumnValue<int, int> voucherValidityDays(int value) => _is.ColumnValue(
    table.voucherValidityDays,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RewardItemTable extends _is.Table<_is.UuidValue?> {
  RewardItemTable({super.tableRelation}) : super(tableName: 'reward_items') {
    updateTable = RewardItemUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    imageUrl = _is.ColumnString(
      'imageUrl',
      this,
    );
    type = _is.ColumnEnum(
      'type',
      this,
      _is.EnumSerialization.byName,
    );
    pointsCost = _is.ColumnInt(
      'pointsCost',
      this,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
    startDate = _is.ColumnDateTime(
      'startDate',
      this,
    );
    endDate = _is.ColumnDateTime(
      'endDate',
      this,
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
    stock = _is.ColumnInt(
      'stock',
      this,
    );
    perCustomerLimit = _is.ColumnInt(
      'perCustomerLimit',
      this,
    );
    vipOnly = _is.ColumnBool(
      'vipOnly',
      this,
      hasDefault: true,
    );
    voucherValidityDays = _is.ColumnInt(
      'voucherValidityDays',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RewardItemUpdateTable updateTable;

  /// Hasta 60 caracteres.
  late final _is.ColumnString name;

  /// Hasta 200 caracteres.
  late final _is.ColumnString description;

  /// La foto, subida con `PUT /rewards/items/:id/image`
  /// (`/images/rewards/<id>/<archivo>.jpg`) o una URL.
  late final _is.ColumnString imageUrl;

  late final _is.ColumnEnum<_i5j0a435.RewardItemType> type;

  /// De 1 a 1 000 000.
  late final _is.ColumnInt pointsCost;

  late final _is.ColumnBool active;

  late final _is.ColumnDateTime startDate;

  late final _is.ColumnDateTime endDate;

  /// discountFixed: cuánto descuenta, en céntimos.
  late final _is.ColumnInt amountCents;

  /// discountPercent: de 1 a 100, y el tope opcional en céntimos.
  late final _is.ColumnInt percent;

  late final _is.ColumnInt maxDiscountCents;

  /// Los descuentos: la compra mínima opcional (después de las promociones).
  late final _is.ColumnInt minPurchaseCents;

  late final _is.ColumnUuid productId;

  /// freeProduct: qué producto y cuántos (de 1 a 20).
  _iubf72bi.ProductTable? _product;

  late final _is.ColumnInt quantity;

  /// Cuántos vales quedan por dar; sin valor, sin límite.
  late final _is.ColumnInt stock;

  /// Cuántos vales de este premio puede tener un cliente (sin contar los
  /// anulados); sin valor, sin límite.
  late final _is.ColumnInt perCustomerLimit;

  /// Solo para clientes VIP activos.
  late final _is.ColumnBool vipOnly;

  /// Días de vigencia del vale desde el canje (de 1 a 365).
  late final _is.ColumnInt voucherValidityDays;

  late final _is.ColumnDateTime createdAt;

  _iubf72bi.ProductTable get product {
    if (_product != null) return _product!;
    _product = _is.createRelationTable(
      relationFieldName: 'product',
      field: RewardItem.t.productId,
      foreignField: _iubf72bi.Product.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iubf72bi.ProductTable(tableRelation: foreignTableRelation),
    );
    return _product!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    name,
    description,
    imageUrl,
    type,
    pointsCost,
    active,
    startDate,
    endDate,
    amountCents,
    percent,
    maxDiscountCents,
    minPurchaseCents,
    productId,
    quantity,
    stock,
    perCustomerLimit,
    vipOnly,
    voucherValidityDays,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'product') {
      return product;
    }
    return null;
  }
}

class RewardItemInclude extends _is.IncludeObject {
  RewardItemInclude._({_iubf72bi.ProductInclude? product}) {
    _product = product;
  }

  _iubf72bi.ProductInclude? _product;

  @override
  Map<String, _is.Include?> get includes => {'product': _product};

  @override
  _is.Table<_is.UuidValue?> get table => RewardItem.t;
}

class RewardItemIncludeList extends _is.IncludeList {
  RewardItemIncludeList._({
    _is.WhereExpressionBuilder<RewardItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardItem.t;
}

class RewardItemRepository {
  const RewardItemRepository._();

  final attachRow = const RewardItemAttachRowRepository._();

  final detachRow = const RewardItemDetachRowRepository._();

  /// Returns a list of [RewardItem]s matching the given query parameters.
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
  Future<List<RewardItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    _is.Transaction? transaction,
    RewardItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardItem>(
      where: where?.call(RewardItem.t),
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardItem] matching the given query parameters.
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
  Future<RewardItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardItemTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    _is.Transaction? transaction,
    RewardItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardItem>(
      where: where?.call(RewardItem.t),
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardItem] by its [id] or null if no such row exists.
  Future<RewardItem?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardItem>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardItem]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardItem]s will have their `id` fields set.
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
  Future<List<RewardItem>> insert(
    _is.DatabaseSession session,
    List<RewardItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardItem] and returns the inserted row.
  ///
  /// The returned [RewardItem] will have its `id` field set.
  Future<RewardItem> insertRow(
    _is.DatabaseSession session,
    RewardItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardItem]s in the list and returns the resulting rows.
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
  /// The returned [RewardItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardItem>> upsert(
    _is.DatabaseSession session,
    List<RewardItem> rows, {
    required _is.ColumnSelections<RewardItemTable> conflictColumns,
    _is.ColumnSelections<RewardItemTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardItem>(
      rows,
      conflictColumns: conflictColumns(RewardItem.t),
      updateColumns: updateColumns?.call(RewardItem.t),
      updateWhere: updateWhere?.call(RewardItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardItem] and returns the resulting row.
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
  /// The returned [RewardItem] will have its `id` field set.
  Future<RewardItem?> upsertRow(
    _is.DatabaseSession session,
    RewardItem row, {
    required _is.ColumnSelections<RewardItemTable> conflictColumns,
    _is.ColumnSelections<RewardItemTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardItem>(
      row,
      conflictColumns: conflictColumns(RewardItem.t),
      updateColumns: updateColumns?.call(RewardItem.t),
      updateWhere: updateWhere?.call(RewardItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardItem>> update(
    _is.DatabaseSession session,
    List<RewardItem> rows, {
    _is.ColumnSelections<RewardItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardItem>(
      rows,
      columns: columns?.call(RewardItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardItem> updateRow(
    _is.DatabaseSession session,
    RewardItem row, {
    _is.ColumnSelections<RewardItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardItem>(
      row,
      columns: columns?.call(RewardItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardItem?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardItem>(
      id,
      columnValues: columnValues(RewardItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardItem>(
      columnValues: columnValues(RewardItem.t.updateTable),
      where: where(RewardItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardItem]s in the list and returns the deleted rows.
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
  Future<List<RewardItem>> delete(
    _is.DatabaseSession session,
    List<RewardItem> rows, {
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardItem>(
      rows,
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardItem].
  Future<RewardItem> deleteRow(
    _is.DatabaseSession session,
    RewardItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardItem>(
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
  Future<List<RewardItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardItemTable> where,
    _is.OrderByBuilder<RewardItemTable>? orderBy,
    _is.OrderByListBuilder<RewardItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardItem>(
      where: where(RewardItem.t),
      orderBy: orderBy?.call(RewardItem.t),
      orderByList: orderByList?.call(RewardItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardItem>(
      where: where?.call(RewardItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardItem>(
      where: where(RewardItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardItemAttachRowRepository {
  const RewardItemAttachRowRepository._();

  /// Creates a relation between the given [RewardItem] and [Product]
  /// by setting the [RewardItem]'s foreign key `productId` to refer to the [Product].
  Future<void> product(
    _is.DatabaseSession session,
    RewardItem rewardItem,
    _iubf72bi.Product product, {
    _is.Transaction? transaction,
  }) async {
    if (rewardItem.id == null) {
      throw ArgumentError.notNull('rewardItem.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $rewardItem = rewardItem.copyWith(productId: product.id);
    await session.db.updateRow<RewardItem>(
      $rewardItem,
      columns: [RewardItem.t.productId],
      transaction: transaction,
    );
  }
}

class RewardItemDetachRowRepository {
  const RewardItemDetachRowRepository._();

  /// Detaches the relation between this [RewardItem] and the [Product] set in `product`
  /// by setting the [RewardItem]'s foreign key `productId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> product(
    _is.DatabaseSession session,
    RewardItem rewardItem, {
    _is.Transaction? transaction,
  }) async {
    if (rewardItem.id == null) {
      throw ArgumentError.notNull('rewardItem.id');
    }

    var $rewardItem = rewardItem.copyWith(productId: null);
    await session.db.updateRow<RewardItem>(
      $rewardItem,
      columns: [RewardItem.t.productId],
      transaction: transaction,
    );
  }
}
