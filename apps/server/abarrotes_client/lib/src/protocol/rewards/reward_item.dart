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
import '../products/product.dart' as _iubf72bi;
import '../rewards/reward_item_type.dart' as _i5j0a435;

/// Un premio del catálogo: lo que se canjea con puntos. Cada tipo usa sus
/// campos (ver RewardItemType); las fechas son días de la tienda
/// (America/Lima), como las reglas: [inicio 00:00, día siguiente al fin 00:00).
abstract class RewardItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? id,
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
    _isc.UuidValue? productId,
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
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      imageUrl: jsonSerialization['imageUrl'] as String?,
      type: _i5j0a435.RewardItemType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      pointsCost: jsonSerialization['pointsCost'] as int,
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      amountCents: jsonSerialization['amountCents'] as int?,
      percent: jsonSerialization['percent'] as int?,
      maxDiscountCents: jsonSerialization['maxDiscountCents'] as int?,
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
      quantity: jsonSerialization['quantity'] as int?,
      stock: jsonSerialization['stock'] as int?,
      perCustomerLimit: jsonSerialization['perCustomerLimit'] as int?,
      vipOnly: jsonSerialization['vipOnly'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['vipOnly']),
      voucherValidityDays: jsonSerialization['voucherValidityDays'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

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

  _isc.UuidValue? productId;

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

  /// Returns a shallow copy of this [RewardItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardItem copyWith({
    _isc.UuidValue? id,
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
    _isc.UuidValue? productId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardItemImpl extends RewardItem {
  _RewardItemImpl({
    _isc.UuidValue? id,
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
    _isc.UuidValue? productId,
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
  @_isc.useResult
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
      id: id is _isc.UuidValue? ? id : this.id,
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
      productId: productId is _isc.UuidValue? ? productId : this.productId,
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
