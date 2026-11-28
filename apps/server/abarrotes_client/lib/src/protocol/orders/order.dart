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
import '../orders/delivery_fee_offer.dart' as _ig0ku1ai;
import '../orders/delivery_fee_status.dart' as _inv9o69z;
import '../orders/fulfillment_type.dart' as _icim3nyh;
import '../orders/order_item.dart' as _iuzd2jqp;
import '../orders/order_status.dart' as _i2b33p21;
import '../users/user.dart' as _iqzoui01;

abstract class Order
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Order._({
    this.id,
    this.number,
    _i2b33p21.OrderStatus? status,
    _icim3nyh.FulfillmentType? fulfillmentType,
    required this.totalCents,
    int? subtotalCents,
    int? discountCents,
    this.deliveryAddress,
    this.deliveryAddressLabel,
    this.deliveryDetails,
    this.deliveryReference,
    this.deliveryLatitude,
    this.deliveryLongitude,
    _inv9o69z.DeliveryFeeStatus? deliveryFeeStatus,
    int? deliveryFeeCents,
    this.deliveryFeeEstimateCents,
    this.deliveryDistanceMeters,
    this.cancelReason,
    this.pickupCode,
    this.readyForPickupAt,
    this.deliveryCode,
    this.deliveredWithoutCodeReason,
    this.pointsEarned,
    int? rewardDiscountCents,
    this.rewardVoucherName,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.customerId,
    this.customer,
    this.items,
    this.deliveryFeeOffers,
  }) : status = status ?? _i2b33p21.OrderStatus.pendingConfirmation,
       fulfillmentType = fulfillmentType ?? _icim3nyh.FulfillmentType.delivery,
       subtotalCents = subtotalCents ?? 0,
       discountCents = discountCents ?? 0,
       deliveryFeeStatus =
           deliveryFeeStatus ?? _inv9o69z.DeliveryFeeStatus.notNeeded,
       deliveryFeeCents = deliveryFeeCents ?? 0,
       rewardDiscountCents = rewardDiscountCents ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Order({
    _isc.UuidValue? id,
    int? number,
    _i2b33p21.OrderStatus? status,
    _icim3nyh.FulfillmentType? fulfillmentType,
    required int totalCents,
    int? subtotalCents,
    int? discountCents,
    String? deliveryAddress,
    String? deliveryAddressLabel,
    String? deliveryDetails,
    String? deliveryReference,
    double? deliveryLatitude,
    double? deliveryLongitude,
    _inv9o69z.DeliveryFeeStatus? deliveryFeeStatus,
    int? deliveryFeeCents,
    int? deliveryFeeEstimateCents,
    int? deliveryDistanceMeters,
    String? cancelReason,
    String? pickupCode,
    DateTime? readyForPickupAt,
    String? deliveryCode,
    String? deliveredWithoutCodeReason,
    int? pointsEarned,
    int? rewardDiscountCents,
    String? rewardVoucherName,
    DateTime? createdAt,
    DateTime? updatedAt,
    required _isc.UuidValue customerId,
    _iqzoui01.User? customer,
    List<_iuzd2jqp.OrderItem>? items,
    List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers,
  }) = _OrderImpl;

  factory Order.fromJson(Map<String, dynamic> jsonSerialization) {
    return Order(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      number: jsonSerialization['number'] as int?,
      status: jsonSerialization['status'] == null
          ? null
          : _i2b33p21.OrderStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      fulfillmentType: jsonSerialization['fulfillmentType'] == null
          ? null
          : _icim3nyh.FulfillmentType.fromJson(
              (jsonSerialization['fulfillmentType'] as String),
            ),
      totalCents: jsonSerialization['totalCents'] as int,
      subtotalCents: jsonSerialization['subtotalCents'] as int?,
      discountCents: jsonSerialization['discountCents'] as int?,
      deliveryAddress: jsonSerialization['deliveryAddress'] as String?,
      deliveryAddressLabel:
          jsonSerialization['deliveryAddressLabel'] as String?,
      deliveryDetails: jsonSerialization['deliveryDetails'] as String?,
      deliveryReference: jsonSerialization['deliveryReference'] as String?,
      deliveryLatitude: (jsonSerialization['deliveryLatitude'] as num?)
          ?.toDouble(),
      deliveryLongitude: (jsonSerialization['deliveryLongitude'] as num?)
          ?.toDouble(),
      deliveryFeeStatus: jsonSerialization['deliveryFeeStatus'] == null
          ? null
          : _inv9o69z.DeliveryFeeStatus.fromJson(
              (jsonSerialization['deliveryFeeStatus'] as String),
            ),
      deliveryFeeCents: jsonSerialization['deliveryFeeCents'] as int?,
      deliveryFeeEstimateCents:
          jsonSerialization['deliveryFeeEstimateCents'] as int?,
      deliveryDistanceMeters:
          jsonSerialization['deliveryDistanceMeters'] as int?,
      cancelReason: jsonSerialization['cancelReason'] as String?,
      pickupCode: jsonSerialization['pickupCode'] as String?,
      readyForPickupAt: jsonSerialization['readyForPickupAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['readyForPickupAt'],
            ),
      deliveryCode: jsonSerialization['deliveryCode'] as String?,
      deliveredWithoutCodeReason:
          jsonSerialization['deliveredWithoutCodeReason'] as String?,
      pointsEarned: jsonSerialization['pointsEarned'] as int?,
      rewardDiscountCents: jsonSerialization['rewardDiscountCents'] as int?,
      rewardVoucherName: jsonSerialization['rewardVoucherName'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      customerId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['customerId'],
      ),
      customer: jsonSerialization['customer'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['customer'],
            ),
      items: jsonSerialization['items'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<List<_iuzd2jqp.OrderItem>>(
              jsonSerialization['items'],
            ),
      deliveryFeeOffers: jsonSerialization['deliveryFeeOffers'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<List<_ig0ku1ai.DeliveryFeeOffer>>(
              jsonSerialization['deliveryFeeOffers'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  /// El número que se le dice al cliente ("Pedido N.º 1024"): correlativo,
  /// desde 1001. Lo pone el servidor al crear el pedido (nextOrderNumber).
  int? number;

  _i2b33p21.OrderStatus status;

  /// A domicilio (por defecto, como todos los pedidos de antes) o recojo en
  /// tienda.
  _icim3nyh.FulfillmentType fulfillmentType;

  /// Lo que se cobra, en céntimos: el subtotal menos los descuentos.
  int totalCents;

  /// A precio normal, sin los regalos (igual al total en los pedidos de
  /// antes de los tipos de promoción).
  int subtotalCents;

  /// Lo que ahorraron las promociones (subtotal − total).
  int discountCents;

  /// Solo a domicilio: el servidor la exige ahí; en recojo va null.
  String? deliveryAddress;

  /// La copia de la dirección guardada que eligió el cliente (editarla o
  /// borrarla después no cambia el pedido): su nombre ("Casa"), el detalle,
  /// la referencia y la ubicación. Null en los pedidos de antes y en los de
  /// una app que manda la dirección en texto.
  String? deliveryAddressLabel;

  String? deliveryDetails;

  String? deliveryReference;

  double? deliveryLatitude;

  double? deliveryLongitude;

  /// El envío acordado (solo a domicilio, con una dirección guardada): en
  /// qué está y el costo vigente (la última propuesta de la tienda; al
  /// aceptarse, el aceptado, que se suma a totalCents; antes, no).
  _inv9o69z.DeliveryFeeStatus deliveryFeeStatus;

  int deliveryFeeCents;

  /// El estimado con la tarifa por km al hacer el pedido (lo que vio el
  /// cliente y la sugerencia del trabajador); null si no hubo.
  int? deliveryFeeEstimateCents;

  /// La distancia de la tienda a la dirección (en línea recta, por el
  /// ajuste por calles), si se conocen las dos ubicaciones.
  int? deliveryDistanceMeters;

  /// Por qué se canceló, si quien lo canceló lo dijo.
  String? cancelReason;

  /// Solo en recojo: 6 caracteres sin 0/O/1/I, que el cliente muestra en caja.
  /// Lo genera el servidor; único en toda la tabla.
  String? pickupCode;

  /// Cuándo quedó listo para recoger.
  DateTime? readyForPickupAt;

  /// Solo a domicilio: como el de recojo, pero lo ve solo el cliente, que se
  /// lo da al repartidor al recibir el pedido. Null en los pedidos de antes
  /// (se entregan sin código).
  String? deliveryCode;

  /// Si se entregó sin el código de entrega: por qué (lo escribe quien
  /// administra la tienda, el único que puede hacerlo).
  String? deliveredWithoutCodeReason;

  /// Los puntos de recompensas que dio al entregarse (los escribe
  /// OrdersService con lo que devuelve OrderEvents.delivered). Null antes.
  int? pointsEarned;

  /// Lo que descontó el vale de recompensas (va incluido en discountCents).
  int rewardDiscountCents;

  /// El nombre del vale que usó, como copia para el ticket y el panel.
  String? rewardVoucherName;

  DateTime createdAt;

  /// Serverpod no tiene @updatedAt: lo actualiza quien modifica el pedido.
  DateTime updatedAt;

  _isc.UuidValue customerId;

  _iqzoui01.User? customer;

  List<_iuzd2jqp.OrderItem>? items;

  List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers;

  /// Returns a shallow copy of this [Order]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Order copyWith({
    _isc.UuidValue? id,
    int? number,
    _i2b33p21.OrderStatus? status,
    _icim3nyh.FulfillmentType? fulfillmentType,
    int? totalCents,
    int? subtotalCents,
    int? discountCents,
    String? deliveryAddress,
    String? deliveryAddressLabel,
    String? deliveryDetails,
    String? deliveryReference,
    double? deliveryLatitude,
    double? deliveryLongitude,
    _inv9o69z.DeliveryFeeStatus? deliveryFeeStatus,
    int? deliveryFeeCents,
    int? deliveryFeeEstimateCents,
    int? deliveryDistanceMeters,
    String? cancelReason,
    String? pickupCode,
    DateTime? readyForPickupAt,
    String? deliveryCode,
    String? deliveredWithoutCodeReason,
    int? pointsEarned,
    int? rewardDiscountCents,
    String? rewardVoucherName,
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? customerId,
    _iqzoui01.User? customer,
    List<_iuzd2jqp.OrderItem>? items,
    List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Order',
      if (id != null) 'id': id?.toJson(),
      if (number != null) 'number': number,
      'status': status.toJson(),
      'fulfillmentType': fulfillmentType.toJson(),
      'totalCents': totalCents,
      'subtotalCents': subtotalCents,
      'discountCents': discountCents,
      if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
      if (deliveryAddressLabel != null)
        'deliveryAddressLabel': deliveryAddressLabel,
      if (deliveryDetails != null) 'deliveryDetails': deliveryDetails,
      if (deliveryReference != null) 'deliveryReference': deliveryReference,
      if (deliveryLatitude != null) 'deliveryLatitude': deliveryLatitude,
      if (deliveryLongitude != null) 'deliveryLongitude': deliveryLongitude,
      'deliveryFeeStatus': deliveryFeeStatus.toJson(),
      'deliveryFeeCents': deliveryFeeCents,
      if (deliveryFeeEstimateCents != null)
        'deliveryFeeEstimateCents': deliveryFeeEstimateCents,
      if (deliveryDistanceMeters != null)
        'deliveryDistanceMeters': deliveryDistanceMeters,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (pickupCode != null) 'pickupCode': pickupCode,
      if (readyForPickupAt != null)
        'readyForPickupAt': readyForPickupAt?.toJson(),
      if (deliveryCode != null) 'deliveryCode': deliveryCode,
      if (deliveredWithoutCodeReason != null)
        'deliveredWithoutCodeReason': deliveredWithoutCodeReason,
      if (pointsEarned != null) 'pointsEarned': pointsEarned,
      'rewardDiscountCents': rewardDiscountCents,
      if (rewardVoucherName != null) 'rewardVoucherName': rewardVoucherName,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'customerId': customerId.toJson(),
      if (customer != null) 'customer': customer?.toJson(),
      if (items != null) 'items': items?.toJson(valueToJson: (v) => v.toJson()),
      if (deliveryFeeOffers != null)
        'deliveryFeeOffers': deliveryFeeOffers?.toJson(
          valueToJson: (v) => v.toJson(),
        ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Order',
      if (id != null) 'id': id?.toJson(),
      if (number != null) 'number': number,
      'status': status.toJson(),
      'fulfillmentType': fulfillmentType.toJson(),
      'totalCents': totalCents,
      'subtotalCents': subtotalCents,
      'discountCents': discountCents,
      if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
      if (deliveryAddressLabel != null)
        'deliveryAddressLabel': deliveryAddressLabel,
      if (deliveryDetails != null) 'deliveryDetails': deliveryDetails,
      if (deliveryReference != null) 'deliveryReference': deliveryReference,
      if (deliveryLatitude != null) 'deliveryLatitude': deliveryLatitude,
      if (deliveryLongitude != null) 'deliveryLongitude': deliveryLongitude,
      'deliveryFeeStatus': deliveryFeeStatus.toJson(),
      'deliveryFeeCents': deliveryFeeCents,
      if (deliveryFeeEstimateCents != null)
        'deliveryFeeEstimateCents': deliveryFeeEstimateCents,
      if (deliveryDistanceMeters != null)
        'deliveryDistanceMeters': deliveryDistanceMeters,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (pickupCode != null) 'pickupCode': pickupCode,
      if (readyForPickupAt != null)
        'readyForPickupAt': readyForPickupAt?.toJson(),
      if (deliveryCode != null) 'deliveryCode': deliveryCode,
      if (deliveredWithoutCodeReason != null)
        'deliveredWithoutCodeReason': deliveredWithoutCodeReason,
      if (pointsEarned != null) 'pointsEarned': pointsEarned,
      'rewardDiscountCents': rewardDiscountCents,
      if (rewardVoucherName != null) 'rewardVoucherName': rewardVoucherName,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'customerId': customerId.toJson(),
      if (customer != null) 'customer': customer?.toJsonForProtocol(),
      if (items != null)
        'items': items?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (deliveryFeeOffers != null)
        'deliveryFeeOffers': deliveryFeeOffers?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrderImpl extends Order {
  _OrderImpl({
    _isc.UuidValue? id,
    int? number,
    _i2b33p21.OrderStatus? status,
    _icim3nyh.FulfillmentType? fulfillmentType,
    required int totalCents,
    int? subtotalCents,
    int? discountCents,
    String? deliveryAddress,
    String? deliveryAddressLabel,
    String? deliveryDetails,
    String? deliveryReference,
    double? deliveryLatitude,
    double? deliveryLongitude,
    _inv9o69z.DeliveryFeeStatus? deliveryFeeStatus,
    int? deliveryFeeCents,
    int? deliveryFeeEstimateCents,
    int? deliveryDistanceMeters,
    String? cancelReason,
    String? pickupCode,
    DateTime? readyForPickupAt,
    String? deliveryCode,
    String? deliveredWithoutCodeReason,
    int? pointsEarned,
    int? rewardDiscountCents,
    String? rewardVoucherName,
    DateTime? createdAt,
    DateTime? updatedAt,
    required _isc.UuidValue customerId,
    _iqzoui01.User? customer,
    List<_iuzd2jqp.OrderItem>? items,
    List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers,
  }) : super._(
         id: id,
         number: number,
         status: status,
         fulfillmentType: fulfillmentType,
         totalCents: totalCents,
         subtotalCents: subtotalCents,
         discountCents: discountCents,
         deliveryAddress: deliveryAddress,
         deliveryAddressLabel: deliveryAddressLabel,
         deliveryDetails: deliveryDetails,
         deliveryReference: deliveryReference,
         deliveryLatitude: deliveryLatitude,
         deliveryLongitude: deliveryLongitude,
         deliveryFeeStatus: deliveryFeeStatus,
         deliveryFeeCents: deliveryFeeCents,
         deliveryFeeEstimateCents: deliveryFeeEstimateCents,
         deliveryDistanceMeters: deliveryDistanceMeters,
         cancelReason: cancelReason,
         pickupCode: pickupCode,
         readyForPickupAt: readyForPickupAt,
         deliveryCode: deliveryCode,
         deliveredWithoutCodeReason: deliveredWithoutCodeReason,
         pointsEarned: pointsEarned,
         rewardDiscountCents: rewardDiscountCents,
         rewardVoucherName: rewardVoucherName,
         createdAt: createdAt,
         updatedAt: updatedAt,
         customerId: customerId,
         customer: customer,
         items: items,
         deliveryFeeOffers: deliveryFeeOffers,
       );

  /// Returns a shallow copy of this [Order]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Order copyWith({
    Object? id = _Undefined,
    Object? number = _Undefined,
    _i2b33p21.OrderStatus? status,
    _icim3nyh.FulfillmentType? fulfillmentType,
    int? totalCents,
    int? subtotalCents,
    int? discountCents,
    Object? deliveryAddress = _Undefined,
    Object? deliveryAddressLabel = _Undefined,
    Object? deliveryDetails = _Undefined,
    Object? deliveryReference = _Undefined,
    Object? deliveryLatitude = _Undefined,
    Object? deliveryLongitude = _Undefined,
    _inv9o69z.DeliveryFeeStatus? deliveryFeeStatus,
    int? deliveryFeeCents,
    Object? deliveryFeeEstimateCents = _Undefined,
    Object? deliveryDistanceMeters = _Undefined,
    Object? cancelReason = _Undefined,
    Object? pickupCode = _Undefined,
    Object? readyForPickupAt = _Undefined,
    Object? deliveryCode = _Undefined,
    Object? deliveredWithoutCodeReason = _Undefined,
    Object? pointsEarned = _Undefined,
    int? rewardDiscountCents,
    Object? rewardVoucherName = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? customerId,
    Object? customer = _Undefined,
    Object? items = _Undefined,
    Object? deliveryFeeOffers = _Undefined,
  }) {
    return Order(
      id: id is _isc.UuidValue? ? id : this.id,
      number: number is int? ? number : this.number,
      status: status ?? this.status,
      fulfillmentType: fulfillmentType ?? this.fulfillmentType,
      totalCents: totalCents ?? this.totalCents,
      subtotalCents: subtotalCents ?? this.subtotalCents,
      discountCents: discountCents ?? this.discountCents,
      deliveryAddress: deliveryAddress is String?
          ? deliveryAddress
          : this.deliveryAddress,
      deliveryAddressLabel: deliveryAddressLabel is String?
          ? deliveryAddressLabel
          : this.deliveryAddressLabel,
      deliveryDetails: deliveryDetails is String?
          ? deliveryDetails
          : this.deliveryDetails,
      deliveryReference: deliveryReference is String?
          ? deliveryReference
          : this.deliveryReference,
      deliveryLatitude: deliveryLatitude is double?
          ? deliveryLatitude
          : this.deliveryLatitude,
      deliveryLongitude: deliveryLongitude is double?
          ? deliveryLongitude
          : this.deliveryLongitude,
      deliveryFeeStatus: deliveryFeeStatus ?? this.deliveryFeeStatus,
      deliveryFeeCents: deliveryFeeCents ?? this.deliveryFeeCents,
      deliveryFeeEstimateCents: deliveryFeeEstimateCents is int?
          ? deliveryFeeEstimateCents
          : this.deliveryFeeEstimateCents,
      deliveryDistanceMeters: deliveryDistanceMeters is int?
          ? deliveryDistanceMeters
          : this.deliveryDistanceMeters,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
      pickupCode: pickupCode is String? ? pickupCode : this.pickupCode,
      readyForPickupAt: readyForPickupAt is DateTime?
          ? readyForPickupAt
          : this.readyForPickupAt,
      deliveryCode: deliveryCode is String? ? deliveryCode : this.deliveryCode,
      deliveredWithoutCodeReason: deliveredWithoutCodeReason is String?
          ? deliveredWithoutCodeReason
          : this.deliveredWithoutCodeReason,
      pointsEarned: pointsEarned is int? ? pointsEarned : this.pointsEarned,
      rewardDiscountCents: rewardDiscountCents ?? this.rewardDiscountCents,
      rewardVoucherName: rewardVoucherName is String?
          ? rewardVoucherName
          : this.rewardVoucherName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      customerId: customerId ?? this.customerId,
      customer: customer is _iqzoui01.User?
          ? customer
          : this.customer?.copyWith(),
      items: items is List<_iuzd2jqp.OrderItem>?
          ? items
          : this.items?.map((e0) => e0.copyWith()).toList(),
      deliveryFeeOffers: deliveryFeeOffers is List<_ig0ku1ai.DeliveryFeeOffer>?
          ? deliveryFeeOffers
          : this.deliveryFeeOffers?.map((e0) => e0.copyWith()).toList(),
    );
  }
}
