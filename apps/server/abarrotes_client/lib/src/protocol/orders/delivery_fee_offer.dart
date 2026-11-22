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
import '../orders/order.dart' as _ij3i88ow;

/// Una propuesta del costo de envío de un pedido: de la tienda o del
/// cliente. Las del pedido, por fecha, son su historial.
abstract class DeliveryFeeOffer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DeliveryFeeOffer._({
    this.id,
    required this.orderId,
    this.order,
    required this.fromCustomer,
    required this.amountCents,
    this.comment,
    this.staffUserId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory DeliveryFeeOffer({
    _isc.UuidValue? id,
    required _isc.UuidValue orderId,
    _ij3i88ow.Order? order,
    required bool fromCustomer,
    required int amountCents,
    String? comment,
    _isc.UuidValue? staffUserId,
    DateTime? createdAt,
  }) = _DeliveryFeeOfferImpl;

  factory DeliveryFeeOffer.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeliveryFeeOffer(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      orderId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['orderId'],
      ),
      order: jsonSerialization['order'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_ij3i88ow.Order>(
              jsonSerialization['order'],
            ),
      fromCustomer: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['fromCustomer'],
      ),
      amountCents: jsonSerialization['amountCents'] as int,
      comment: jsonSerialization['comment'] as String?,
      staffUserId: jsonSerialization['staffUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['staffUserId'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue orderId;

  _ij3i88ow.Order? order;

  /// Del cliente (negociar) o de la tienda (proponer).
  bool fromCustomer;

  int amountCents;

  /// Lo que escribió quien propuso ("Es cerca, a 5 cuadras").
  String? comment;

  /// Quién de la tienda la hizo (null si es del cliente).
  _isc.UuidValue? staffUserId;

  DateTime createdAt;

  /// Returns a shallow copy of this [DeliveryFeeOffer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DeliveryFeeOffer copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? orderId,
    _ij3i88ow.Order? order,
    bool? fromCustomer,
    int? amountCents,
    String? comment,
    _isc.UuidValue? staffUserId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeliveryFeeOffer',
      if (id != null) 'id': id?.toJson(),
      'orderId': orderId.toJson(),
      if (order != null) 'order': order?.toJson(),
      'fromCustomer': fromCustomer,
      'amountCents': amountCents,
      if (comment != null) 'comment': comment,
      if (staffUserId != null) 'staffUserId': staffUserId?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeliveryFeeOffer',
      if (id != null) 'id': id?.toJson(),
      'orderId': orderId.toJson(),
      if (order != null) 'order': order?.toJsonForProtocol(),
      'fromCustomer': fromCustomer,
      'amountCents': amountCents,
      if (comment != null) 'comment': comment,
      if (staffUserId != null) 'staffUserId': staffUserId?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeliveryFeeOfferImpl extends DeliveryFeeOffer {
  _DeliveryFeeOfferImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue orderId,
    _ij3i88ow.Order? order,
    required bool fromCustomer,
    required int amountCents,
    String? comment,
    _isc.UuidValue? staffUserId,
    DateTime? createdAt,
  }) : super._(
         id: id,
         orderId: orderId,
         order: order,
         fromCustomer: fromCustomer,
         amountCents: amountCents,
         comment: comment,
         staffUserId: staffUserId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [DeliveryFeeOffer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DeliveryFeeOffer copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? orderId,
    Object? order = _Undefined,
    bool? fromCustomer,
    int? amountCents,
    Object? comment = _Undefined,
    Object? staffUserId = _Undefined,
    DateTime? createdAt,
  }) {
    return DeliveryFeeOffer(
      id: id is _isc.UuidValue? ? id : this.id,
      orderId: orderId ?? this.orderId,
      order: order is _ij3i88ow.Order? ? order : this.order?.copyWith(),
      fromCustomer: fromCustomer ?? this.fromCustomer,
      amountCents: amountCents ?? this.amountCents,
      comment: comment is String? ? comment : this.comment,
      staffUserId: staffUserId is _isc.UuidValue?
          ? staffUserId
          : this.staffUserId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
