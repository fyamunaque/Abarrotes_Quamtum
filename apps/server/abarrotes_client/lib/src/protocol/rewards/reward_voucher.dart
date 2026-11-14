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
import '../rewards/reward_item.dart' as _im53pfvo;
import '../rewards/reward_item_type.dart' as _i5j0a435;
import '../rewards/reward_voucher_status.dart' as _irct4lfv;
import '../users/user.dart' as _iqzoui01;

/// Un vale: lo que deja canjear un premio. Guarda una copia del premio
/// (editarlo no cambia los vales ya dados) y su estado.
abstract class RewardVoucher
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? id,
    required String code,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required _isc.UuidValue itemId,
    _im53pfvo.RewardItem? item,
    required String name,
    required _i5j0a435.RewardItemType type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    int? quantity,
    required int pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    required DateTime expiresAt,
    _isc.UuidValue? orderId,
    DateTime? usedAt,
    String? deliveredByEmail,
    String? cancelReason,
  }) = _RewardVoucherImpl;

  factory RewardVoucher.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardVoucher(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      code: jsonSerialization['code'] as String,
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      itemId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['itemId']),
      item: jsonSerialization['item'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_im53pfvo.RewardItem>(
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
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['productId'],
            ),
      quantity: jsonSerialization['quantity'] as int?,
      pointsSpent: jsonSerialization['pointsSpent'] as int,
      status: jsonSerialization['status'] == null
          ? null
          : _irct4lfv.RewardVoucherStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      orderId: jsonSerialization['orderId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['orderId']),
      usedAt: jsonSerialization['usedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['usedAt']),
      deliveredByEmail: jsonSerialization['deliveredByEmail'] as String?,
      cancelReason: jsonSerialization['cancelReason'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  /// 8 caracteres sin 0/O/1/I: el cliente lo muestra en la tienda.
  String code;

  _isc.UuidValue userId;

  _iqzoui01.User? user;

  _isc.UuidValue itemId;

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
  _isc.UuidValue? productId;

  int? quantity;

  int pointsSpent;

  _irct4lfv.RewardVoucherStatus status;

  DateTime createdAt;

  DateTime expiresAt;

  /// El pedido que lo usó (sin relación: pedidos no depende de recompensas).
  _isc.UuidValue? orderId;

  DateTime? usedAt;

  /// Quién entregó el premio en la tienda.
  String? deliveredByEmail;

  /// Por qué lo anuló el personal.
  String? cancelReason;

  /// Returns a shallow copy of this [RewardVoucher]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardVoucher copyWith({
    _isc.UuidValue? id,
    String? code,
    _isc.UuidValue? userId,
    _iqzoui01.User? user,
    _isc.UuidValue? itemId,
    _im53pfvo.RewardItem? item,
    String? name,
    _i5j0a435.RewardItemType? type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    int? quantity,
    int? pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    _isc.UuidValue? orderId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardVoucherImpl extends RewardVoucher {
  _RewardVoucherImpl({
    _isc.UuidValue? id,
    required String code,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required _isc.UuidValue itemId,
    _im53pfvo.RewardItem? item,
    required String name,
    required _i5j0a435.RewardItemType type,
    int? amountCents,
    int? percent,
    int? maxDiscountCents,
    int? minPurchaseCents,
    _isc.UuidValue? productId,
    int? quantity,
    required int pointsSpent,
    _irct4lfv.RewardVoucherStatus? status,
    DateTime? createdAt,
    required DateTime expiresAt,
    _isc.UuidValue? orderId,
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
  @_isc.useResult
  @override
  RewardVoucher copyWith({
    Object? id = _Undefined,
    String? code,
    _isc.UuidValue? userId,
    Object? user = _Undefined,
    _isc.UuidValue? itemId,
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
      id: id is _isc.UuidValue? ? id : this.id,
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
      productId: productId is _isc.UuidValue? ? productId : this.productId,
      quantity: quantity is int? ? quantity : this.quantity,
      pointsSpent: pointsSpent ?? this.pointsSpent,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      orderId: orderId is _isc.UuidValue? ? orderId : this.orderId,
      usedAt: usedAt is DateTime? ? usedAt : this.usedAt,
      deliveredByEmail: deliveredByEmail is String?
          ? deliveredByEmail
          : this.deliveredByEmail,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
    );
  }
}
