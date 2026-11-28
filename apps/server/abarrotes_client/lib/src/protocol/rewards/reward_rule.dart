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
import 'package:abarrotes_client/src/protocol/protocol.dart' as _iv4mbvnl;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../categories/category.dart' as _igagfyw0;
import '../products/product.dart' as _iubf72bi;
import '../rewards/reward_milestone.dart' as _ipuk0nab;
import '../rewards/reward_rule_type.dart' as _i4upj23o;

/// Una regla que da puntos. Cada tipo usa sus campos (ver RewardRuleType);
/// las fechas son días de la tienda (America/Lima), como las promociones:
/// [inicio 00:00, día siguiente al fin 00:00).
abstract class RewardRule
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? id,
    required String name,
    required _i4upj23o.RewardRuleType type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    _iubf72bi.Product? product,
    _isc.UuidValue? categoryId,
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
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      type: _i4upj23o.RewardRuleType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      pointsPerStep: jsonSerialization['pointsPerStep'] as int?,
      stepCents: jsonSerialization['stepCents'] as int?,
      minPurchaseCents: jsonSerialization['minPurchaseCents'] as int?,
      productId: jsonSerialization['productId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['productId'],
            ),
      product: jsonSerialization['product'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iubf72bi.Product>(
              jsonSerialization['product'],
            ),
      categoryId: jsonSerialization['categoryId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['categoryId'],
            ),
      category: jsonSerialization['category'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_igagfyw0.Category>(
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
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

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

  _isc.UuidValue? productId;

  /// productBonus: el producto.
  _iubf72bi.Product? product;

  _isc.UuidValue? categoryId;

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

  /// Returns a shallow copy of this [RewardRule]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardRule copyWith({
    _isc.UuidValue? id,
    String? name,
    _i4upj23o.RewardRuleType? type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    _iubf72bi.Product? product,
    _isc.UuidValue? categoryId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardRuleImpl extends RewardRule {
  _RewardRuleImpl({
    _isc.UuidValue? id,
    required String name,
    required _i4upj23o.RewardRuleType type,
    bool? active,
    DateTime? startDate,
    DateTime? endDate,
    int? pointsPerStep,
    int? stepCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    _iubf72bi.Product? product,
    _isc.UuidValue? categoryId,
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
  @_isc.useResult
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
      id: id is _isc.UuidValue? ? id : this.id,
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
      productId: productId is _isc.UuidValue? ? productId : this.productId,
      product: product is _iubf72bi.Product?
          ? product
          : this.product?.copyWith(),
      categoryId: categoryId is _isc.UuidValue? ? categoryId : this.categoryId,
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
