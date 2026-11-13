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
import '../categories/category.dart' as _igagfyw0;
import '../products/product.dart' as _iubf72bi;
import '../rewards/reward_milestone.dart' as _ipuk0nab;
import '../rewards/reward_rule_type.dart' as _i4upj23o;

/// Una regla que da puntos. Cada tipo usa sus campos (ver RewardRuleType);
/// las fechas son días de la tienda (America/Lima), como las promociones:
/// [inicio 00:00, día siguiente al fin 00:00).
abstract class RewardRule
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RewardRule._({
    this.id,
    required this.name,
    required this.type,
    bool? active,
    this.startDate,
    this.endDate,
    this.pointsPerStep,
    this.stepCents,
    this.minPurchaseCents,
    this.productId,
    this.product,
    this.categoryId,
    this.category,
    this.pointsPerUnit,
    this.multiplierPercent,
    this.milestone,
    this.points,
    this.inviterPoints,
    this.inviteePoints,
    DateTime? createdAt,
  }) : active = active ?? true,
       createdAt = createdAt ?? DateTime.now();

  factory RewardRule({
    _is.UuidValue? id,
    required String name,
    required _i4upj23o.RewardRuleType type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    _is.UuidValue? categoryId,
    _igagfyw0.Category? category,
    int? pointsPerUnit,
    int? multiplierPercent,
    _ipuk0nab.RewardMilestone? milestone,
    int? points,
    int? inviterPoints,
    int? inviteePoints,
    DateTime? createdAt,
  }) = _RewardRuleImpl;

  factory RewardRule.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardRule(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      type: _i4upj23o.RewardRuleType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      pointsPerStep: jsonSerialization['pointsPerStep'] as int?,
      stepCents: jsonSerialization['stepCents'] as int?,
      minPurchaseCents: jsonSerialization['minPurchaseCents'] as int?,
      productId: jsonSerialization['productId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['productId']),
      product: jsonSerialization['product'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iubf72bi.Product>(
              jsonSerialization['product'],
            ),
      categoryId: jsonSerialization['categoryId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['categoryId'],
            ),
      category: jsonSerialization['category'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_igagfyw0.Category>(
              jsonSerialization['category'],
            ),
      pointsPerUnit: jsonSerialization['pointsPerUnit'] as int?,
      multiplierPercent: jsonSerialization['multiplierPercent'] as int?,
      milestone: jsonSerialization['milestone'] == null
          ? null
          : _ipuk0nab.RewardMilestone.fromJson(
              (jsonSerialization['milestone'] as String),
            ),
      points: jsonSerialization['points'] as int?,
      inviterPoints: jsonSerialization['inviterPoints'] as int?,
      inviteePoints: jsonSerialization['inviteePoints'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RewardRuleTable();

  static const db = RewardRuleRepository._();

  @override
  _is.UuidValue? id;

  String name;

  _i4upj23o.RewardRuleType type;

  bool active;

  DateTime? startDate;

  DateTime? endDate;

  /// purchase y los extras: X puntos por cada S/ Y (en céntimos).
  int? pointsPerStep;

  int? stepCents;

  /// purchase: el total mínimo, en céntimos.
  int? minPurchaseCents;

  _is.UuidValue? productId;

  /// productBonus: el producto.
  _iubf72bi.Product? product;

  _is.UuidValue? categoryId;

  /// categoryBonus: la categoría.
  _igagfyw0.Category? category;

  /// Los extras: puntos por unidad (en lugar del par pointsPerStep/stepCents).
  int? pointsPerUnit;

  /// campaign: el multiplicador en porcentaje (200 es ×2).
  int? multiplierPercent;

  /// milestone: qué hito y cuántos puntos.
  _ipuk0nab.RewardMilestone? milestone;

  int? points;

  /// referral: puntos para quien invita y para el invitado.
  int? inviterPoints;

  int? inviteePoints;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RewardRule]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RewardRule copyWith({
    _is.UuidValue? id,
    String? name,
    _i4upj23o.RewardRuleType? type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    _is.UuidValue? categoryId,
    _igagfyw0.Category? category,
    int? pointsPerUnit,
    int? multiplierPercent,
    _ipuk0nab.RewardMilestone? milestone,
    int? points,
    int? inviterPoints,
    int? inviteePoints,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardRule',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'type': type.toJson(),
      'active': active,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      if (pointsPerStep != null) 'pointsPerStep': pointsPerStep,
      if (stepCents != null) 'stepCents': stepCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (product != null) 'product': product?.toJson(),
      if (categoryId != null) 'categoryId': categoryId?.toJson(),
      if (category != null) 'category': category?.toJson(),
      if (pointsPerUnit != null) 'pointsPerUnit': pointsPerUnit,
      if (multiplierPercent != null) 'multiplierPercent': multiplierPercent,
      if (milestone != null) 'milestone': milestone?.toJson(),
      if (points != null) 'points': points,
      if (inviterPoints != null) 'inviterPoints': inviterPoints,
      if (inviteePoints != null) 'inviteePoints': inviteePoints,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardRule',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'type': type.toJson(),
      'active': active,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      if (pointsPerStep != null) 'pointsPerStep': pointsPerStep,
      if (stepCents != null) 'stepCents': stepCents,
      if (minPurchaseCents != null) 'minPurchaseCents': minPurchaseCents,
      if (productId != null) 'productId': productId?.toJson(),
      if (product != null) 'product': product?.toJsonForProtocol(),
      if (categoryId != null) 'categoryId': categoryId?.toJson(),
      if (category != null) 'category': category?.toJsonForProtocol(),
      if (pointsPerUnit != null) 'pointsPerUnit': pointsPerUnit,
      if (multiplierPercent != null) 'multiplierPercent': multiplierPercent,
      if (milestone != null) 'milestone': milestone?.toJson(),
      if (points != null) 'points': points,
      if (inviterPoints != null) 'inviterPoints': inviterPoints,
      if (inviteePoints != null) 'inviteePoints': inviteePoints,
      'createdAt': createdAt.toJson(),
    };
  }

  static RewardRuleInclude include({
    _iubf72bi.ProductInclude? product,
    _igagfyw0.CategoryInclude? category,
  }) {
    return RewardRuleInclude._(
      product: product,
      category: category,
    );
  }

  static RewardRuleIncludeList includeList({
    _is.WhereExpressionBuilder<RewardRuleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    RewardRuleInclude? include,
  }) {
    return RewardRuleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardRuleImpl extends RewardRule {
  _RewardRuleImpl({
    _is.UuidValue? id,
    required String name,
    required _i4upj23o.RewardRuleType type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _is.UuidValue? productId,
    _iubf72bi.Product? product,
    _is.UuidValue? categoryId,
    _igagfyw0.Category? category,
    int? pointsPerUnit,
    int? multiplierPercent,
    _ipuk0nab.RewardMilestone? milestone,
    int? points,
    int? inviterPoints,
    int? inviteePoints,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         type: type,
         active: active,
         startDate: startDate,
         endDate: endDate,
         pointsPerStep: pointsPerStep,
         stepCents: stepCents,
         minPurchaseCents: minPurchaseCents,
         productId: productId,
         product: product,
         categoryId: categoryId,
         category: category,
         pointsPerUnit: pointsPerUnit,
         multiplierPercent: multiplierPercent,
         milestone: milestone,
         points: points,
         inviterPoints: inviterPoints,
         inviteePoints: inviteePoints,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardRule]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RewardRule copyWith({
    Object? id = _Undefined,
    String? name,
    _i4upj23o.RewardRuleType? type,
    bool? active,
    Object? startDate = _Undefined,
    Object? endDate = _Undefined,
    Object? pointsPerStep = _Undefined,
    Object? stepCents = _Undefined,
    Object? minPurchaseCents = _Undefined,
    Object? productId = _Undefined,
    Object? product = _Undefined,
    Object? categoryId = _Undefined,
    Object? category = _Undefined,
    Object? pointsPerUnit = _Undefined,
    Object? multiplierPercent = _Undefined,
    Object? milestone = _Undefined,
    Object? points = _Undefined,
    Object? inviterPoints = _Undefined,
    Object? inviteePoints = _Undefined,
    DateTime? createdAt,
  }) {
    return RewardRule(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      active: active ?? this.active,
      startDate: startDate is DateTime? ? startDate : this.startDate,
      endDate: endDate is DateTime? ? endDate : this.endDate,
      pointsPerStep: pointsPerStep is int? ? pointsPerStep : this.pointsPerStep,
      stepCents: stepCents is int? ? stepCents : this.stepCents,
      minPurchaseCents: minPurchaseCents is int?
          ? minPurchaseCents
          : this.minPurchaseCents,
      productId: productId is _is.UuidValue? ? productId : this.productId,
      product: product is _iubf72bi.Product?
          ? product
          : this.product?.copyWith(),
      categoryId: categoryId is _is.UuidValue? ? categoryId : this.categoryId,
      category: category is _igagfyw0.Category?
          ? category
          : this.category?.copyWith(),
      pointsPerUnit: pointsPerUnit is int? ? pointsPerUnit : this.pointsPerUnit,
      multiplierPercent: multiplierPercent is int?
          ? multiplierPercent
          : this.multiplierPercent,
      milestone: milestone is _ipuk0nab.RewardMilestone?
          ? milestone
          : this.milestone,
      points: points is int? ? points : this.points,
      inviterPoints: inviterPoints is int? ? inviterPoints : this.inviterPoints,
      inviteePoints: inviteePoints is int? ? inviteePoints : this.inviteePoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RewardRuleUpdateTable extends _is.UpdateTable<RewardRuleTable> {
  RewardRuleUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_i4upj23o.RewardRuleType, _i4upj23o.RewardRuleType> type(
    _i4upj23o.RewardRuleType value,
  ) => _is.ColumnValue(
    table.type,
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

  _is.ColumnValue<int, int> pointsPerStep(int? value) => _is.ColumnValue(
    table.pointsPerStep,
    value,
  );

  _is.ColumnValue<int, int> stepCents(int? value) => _is.ColumnValue(
    table.stepCents,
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

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> categoryId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.categoryId,
    value,
  );

  _is.ColumnValue<int, int> pointsPerUnit(int? value) => _is.ColumnValue(
    table.pointsPerUnit,
    value,
  );

  _is.ColumnValue<int, int> multiplierPercent(int? value) => _is.ColumnValue(
    table.multiplierPercent,
    value,
  );

  _is.ColumnValue<_ipuk0nab.RewardMilestone, _ipuk0nab.RewardMilestone>
  milestone(_ipuk0nab.RewardMilestone? value) => _is.ColumnValue(
    table.milestone,
    value,
  );

  _is.ColumnValue<int, int> points(int? value) => _is.ColumnValue(
    table.points,
    value,
  );

  _is.ColumnValue<int, int> inviterPoints(int? value) => _is.ColumnValue(
    table.inviterPoints,
    value,
  );

  _is.ColumnValue<int, int> inviteePoints(int? value) => _is.ColumnValue(
    table.inviteePoints,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RewardRuleTable extends _is.Table<_is.UuidValue?> {
  RewardRuleTable({super.tableRelation}) : super(tableName: 'reward_rules') {
    updateTable = RewardRuleUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    type = _is.ColumnEnum(
      'type',
      this,
      _is.EnumSerialization.byName,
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
    pointsPerStep = _is.ColumnInt(
      'pointsPerStep',
      this,
    );
    stepCents = _is.ColumnInt(
      'stepCents',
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
    categoryId = _is.ColumnUuid(
      'categoryId',
      this,
    );
    pointsPerUnit = _is.ColumnInt(
      'pointsPerUnit',
      this,
    );
    multiplierPercent = _is.ColumnInt(
      'multiplierPercent',
      this,
    );
    milestone = _is.ColumnEnum(
      'milestone',
      this,
      _is.EnumSerialization.byName,
    );
    points = _is.ColumnInt(
      'points',
      this,
    );
    inviterPoints = _is.ColumnInt(
      'inviterPoints',
      this,
    );
    inviteePoints = _is.ColumnInt(
      'inviteePoints',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final RewardRuleUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnEnum<_i4upj23o.RewardRuleType> type;

  late final _is.ColumnBool active;

  late final _is.ColumnDateTime startDate;

  late final _is.ColumnDateTime endDate;

  /// purchase y los extras: X puntos por cada S/ Y (en céntimos).
  late final _is.ColumnInt pointsPerStep;

  late final _is.ColumnInt stepCents;

  /// purchase: el total mínimo, en céntimos.
  late final _is.ColumnInt minPurchaseCents;

  late final _is.ColumnUuid productId;

  /// productBonus: el producto.
  _iubf72bi.ProductTable? _product;

  late final _is.ColumnUuid categoryId;

  /// categoryBonus: la categoría.
  _igagfyw0.CategoryTable? _category;

  /// Los extras: puntos por unidad (en lugar del par pointsPerStep/stepCents).
  late final _is.ColumnInt pointsPerUnit;

  /// campaign: el multiplicador en porcentaje (200 es ×2).
  late final _is.ColumnInt multiplierPercent;

  /// milestone: qué hito y cuántos puntos.
  late final _is.ColumnEnum<_ipuk0nab.RewardMilestone> milestone;

  late final _is.ColumnInt points;

  /// referral: puntos para quien invita y para el invitado.
  late final _is.ColumnInt inviterPoints;

  late final _is.ColumnInt inviteePoints;

  late final _is.ColumnDateTime createdAt;

  _iubf72bi.ProductTable get product {
    if (_product != null) return _product!;
    _product = _is.createRelationTable(
      relationFieldName: 'product',
      field: RewardRule.t.productId,
      foreignField: _iubf72bi.Product.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iubf72bi.ProductTable(tableRelation: foreignTableRelation),
    );
    return _product!;
  }

  _igagfyw0.CategoryTable get category {
    if (_category != null) return _category!;
    _category = _is.createRelationTable(
      relationFieldName: 'category',
      field: RewardRule.t.categoryId,
      foreignField: _igagfyw0.Category.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _igagfyw0.CategoryTable(tableRelation: foreignTableRelation),
    );
    return _category!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    name,
    type,
    active,
    startDate,
    endDate,
    pointsPerStep,
    stepCents,
    minPurchaseCents,
    productId,
    categoryId,
    pointsPerUnit,
    multiplierPercent,
    milestone,
    points,
    inviterPoints,
    inviteePoints,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'product') {
      return product;
    }
    if (relationField == 'category') {
      return category;
    }
    return null;
  }
}

class RewardRuleInclude extends _is.IncludeObject {
  RewardRuleInclude._({
    _iubf72bi.ProductInclude? product,
    _igagfyw0.CategoryInclude? category,
  }) {
    _product = product;
    _category = category;
  }

  _iubf72bi.ProductInclude? _product;

  _igagfyw0.CategoryInclude? _category;

  @override
  Map<String, _is.Include?> get includes => {
    'product': _product,
    'category': _category,
  };

  @override
  _is.Table<_is.UuidValue?> get table => RewardRule.t;
}

class RewardRuleIncludeList extends _is.IncludeList {
  RewardRuleIncludeList._({
    _is.WhereExpressionBuilder<RewardRuleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RewardRule.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RewardRule.t;
}

class RewardRuleRepository {
  const RewardRuleRepository._();

  final attachRow = const RewardRuleAttachRowRepository._();

  final detachRow = const RewardRuleDetachRowRepository._();

  /// Returns a list of [RewardRule]s matching the given query parameters.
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
  Future<List<RewardRule>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardRuleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    _is.Transaction? transaction,
    RewardRuleInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RewardRule>(
      where: where?.call(RewardRule.t),
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RewardRule] matching the given query parameters.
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
  Future<RewardRule?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardRuleTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    _is.Transaction? transaction,
    RewardRuleInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RewardRule>(
      where: where?.call(RewardRule.t),
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RewardRule] by its [id] or null if no such row exists.
  Future<RewardRule?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RewardRuleInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RewardRule>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RewardRule]s in the list and returns the inserted rows.
  ///
  /// The returned [RewardRule]s will have their `id` fields set.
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
  Future<List<RewardRule>> insert(
    _is.DatabaseSession session,
    List<RewardRule> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RewardRule>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RewardRule] and returns the inserted row.
  ///
  /// The returned [RewardRule] will have its `id` field set.
  Future<RewardRule> insertRow(
    _is.DatabaseSession session,
    RewardRule row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RewardRule>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RewardRule]s in the list and returns the resulting rows.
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
  /// The returned [RewardRule]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardRule>> upsert(
    _is.DatabaseSession session,
    List<RewardRule> rows, {
    required _is.ColumnSelections<RewardRuleTable> conflictColumns,
    _is.ColumnSelections<RewardRuleTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardRuleTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RewardRule>(
      rows,
      conflictColumns: conflictColumns(RewardRule.t),
      updateColumns: updateColumns?.call(RewardRule.t),
      updateWhere: updateWhere?.call(RewardRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RewardRule] and returns the resulting row.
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
  /// The returned [RewardRule] will have its `id` field set.
  Future<RewardRule?> upsertRow(
    _is.DatabaseSession session,
    RewardRule row, {
    required _is.ColumnSelections<RewardRuleTable> conflictColumns,
    _is.ColumnSelections<RewardRuleTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardRuleTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RewardRule>(
      row,
      conflictColumns: conflictColumns(RewardRule.t),
      updateColumns: updateColumns?.call(RewardRule.t),
      updateWhere: updateWhere?.call(RewardRule.t),
      transaction: transaction,
    );
  }

  /// Updates all [RewardRule]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardRule>> update(
    _is.DatabaseSession session,
    List<RewardRule> rows, {
    _is.ColumnSelections<RewardRuleTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RewardRule>(
      rows,
      columns: columns?.call(RewardRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RewardRule]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RewardRule> updateRow(
    _is.DatabaseSession session,
    RewardRule row, {
    _is.ColumnSelections<RewardRuleTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RewardRule>(
      row,
      columns: columns?.call(RewardRule.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RewardRule] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RewardRule?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RewardRuleUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RewardRule>(
      id,
      columnValues: columnValues(RewardRule.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RewardRule]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RewardRule>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardRuleUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardRuleTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RewardRule>(
      columnValues: columnValues(RewardRule.t.updateTable),
      where: where(RewardRule.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RewardRule]s in the list and returns the deleted rows.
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
  Future<List<RewardRule>> delete(
    _is.DatabaseSession session,
    List<RewardRule> rows, {
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RewardRule>(
      rows,
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RewardRule].
  Future<RewardRule> deleteRow(
    _is.DatabaseSession session,
    RewardRule row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RewardRule>(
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
  Future<List<RewardRule>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardRuleTable> where,
    _is.OrderByBuilder<RewardRuleTable>? orderBy,
    _is.OrderByListBuilder<RewardRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RewardRule>(
      where: where(RewardRule.t),
      orderBy: orderBy?.call(RewardRule.t),
      orderByList: orderByList?.call(RewardRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardRuleTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RewardRule>(
      where: where?.call(RewardRule.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RewardRule] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardRuleTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RewardRule>(
      where: where(RewardRule.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RewardRuleAttachRowRepository {
  const RewardRuleAttachRowRepository._();

  /// Creates a relation between the given [RewardRule] and [Product]
  /// by setting the [RewardRule]'s foreign key `productId` to refer to the [Product].
  Future<void> product(
    _is.DatabaseSession session,
    RewardRule rewardRule,
    _iubf72bi.Product product, {
    _is.Transaction? transaction,
  }) async {
    if (rewardRule.id == null) {
      throw ArgumentError.notNull('rewardRule.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $rewardRule = rewardRule.copyWith(productId: product.id);
    await session.db.updateRow<RewardRule>(
      $rewardRule,
      columns: [RewardRule.t.productId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RewardRule] and [Category]
  /// by setting the [RewardRule]'s foreign key `categoryId` to refer to the [Category].
  Future<void> category(
    _is.DatabaseSession session,
    RewardRule rewardRule,
    _igagfyw0.Category category, {
    _is.Transaction? transaction,
  }) async {
    if (rewardRule.id == null) {
      throw ArgumentError.notNull('rewardRule.id');
    }
    if (category.id == null) {
      throw ArgumentError.notNull('category.id');
    }

    var $rewardRule = rewardRule.copyWith(categoryId: category.id);
    await session.db.updateRow<RewardRule>(
      $rewardRule,
      columns: [RewardRule.t.categoryId],
      transaction: transaction,
    );
  }
}

class RewardRuleDetachRowRepository {
  const RewardRuleDetachRowRepository._();

  /// Detaches the relation between this [RewardRule] and the [Product] set in `product`
  /// by setting the [RewardRule]'s foreign key `productId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> product(
    _is.DatabaseSession session,
    RewardRule rewardRule, {
    _is.Transaction? transaction,
  }) async {
    if (rewardRule.id == null) {
      throw ArgumentError.notNull('rewardRule.id');
    }

    var $rewardRule = rewardRule.copyWith(productId: null);
    await session.db.updateRow<RewardRule>(
      $rewardRule,
      columns: [RewardRule.t.productId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [RewardRule] and the [Category] set in `category`
  /// by setting the [RewardRule]'s foreign key `categoryId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> category(
    _is.DatabaseSession session,
    RewardRule rewardRule, {
    _is.Transaction? transaction,
  }) async {
    if (rewardRule.id == null) {
      throw ArgumentError.notNull('rewardRule.id');
    }

    var $rewardRule = rewardRule.copyWith(categoryId: null);
    await session.db.updateRow<RewardRule>(
      $rewardRule,
      columns: [RewardRule.t.categoryId],
      transaction: transaction,
    );
  }
}
