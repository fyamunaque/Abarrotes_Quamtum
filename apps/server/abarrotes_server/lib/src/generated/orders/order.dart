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
import '../orders/delivery_fee_offer.dart' as _ig0ku1ai;
import '../orders/delivery_fee_status.dart' as _inv9o69z;
import '../orders/fulfillment_type.dart' as _icim3nyh;
import '../orders/order_item.dart' as _iuzd2jqp;
import '../orders/order_status.dart' as _i2b33p21;
import '../users/user.dart' as _iqzoui01;

abstract class Order
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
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
    _is.UuidValue? id,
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
    required _is.UuidValue customerId,
    _iqzoui01.User? customer,
    List<_iuzd2jqp.OrderItem>? items,
    List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers,
  }) = _OrderImpl;

  factory Order.fromJson(Map<String, dynamic> jsonSerialization) {
    return Order(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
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
          : _is.DateTimeJsonExtension.fromJson(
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
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      customerId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['customerId'],
      ),
      customer: jsonSerialization['customer'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['customer'],
            ),
      items: jsonSerialization['items'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<List<_iuzd2jqp.OrderItem>>(
              jsonSerialization['items'],
            ),
      deliveryFeeOffers: jsonSerialization['deliveryFeeOffers'] == null
          ? null
          : _i1p9jj0z.Protocol().deserialize<List<_ig0ku1ai.DeliveryFeeOffer>>(
              jsonSerialization['deliveryFeeOffers'],
            ),
    );
  }

  static final t = OrderTable();

  static const db = OrderRepository._();

  @override
  _is.UuidValue? id;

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

  _is.UuidValue customerId;

  _iqzoui01.User? customer;

  List<_iuzd2jqp.OrderItem>? items;

  List<_ig0ku1ai.DeliveryFeeOffer>? deliveryFeeOffers;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Order]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Order copyWith({
    _is.UuidValue? id,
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
    _is.UuidValue? customerId,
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

  static OrderInclude include({
    _iqzoui01.UserInclude? customer,
    _iuzd2jqp.OrderItemIncludeList? items,
    _ig0ku1ai.DeliveryFeeOfferIncludeList? deliveryFeeOffers,
  }) {
    return OrderInclude._(
      customer: customer,
      items: items,
      deliveryFeeOffers: deliveryFeeOffers,
    );
  }

  static OrderIncludeList includeList({
    _is.WhereExpressionBuilder<OrderTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    OrderInclude? include,
  }) {
    return OrderIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrderImpl extends Order {
  _OrderImpl({
    _is.UuidValue? id,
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
    required _is.UuidValue customerId,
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
  @_is.useResult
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
    _is.UuidValue? customerId,
    Object? customer = _Undefined,
    Object? items = _Undefined,
    Object? deliveryFeeOffers = _Undefined,
  }) {
    return Order(
      id: id is _is.UuidValue? ? id : this.id,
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

class OrderUpdateTable extends _is.UpdateTable<OrderTable> {
  OrderUpdateTable(super.table);

  _is.ColumnValue<int, int> number(int? value) => _is.ColumnValue(
    table.number,
    value,
  );

  _is.ColumnValue<_i2b33p21.OrderStatus, _i2b33p21.OrderStatus> status(
    _i2b33p21.OrderStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_icim3nyh.FulfillmentType, _icim3nyh.FulfillmentType>
  fulfillmentType(_icim3nyh.FulfillmentType value) => _is.ColumnValue(
    table.fulfillmentType,
    value,
  );

  _is.ColumnValue<int, int> totalCents(int value) => _is.ColumnValue(
    table.totalCents,
    value,
  );

  _is.ColumnValue<int, int> subtotalCents(int value) => _is.ColumnValue(
    table.subtotalCents,
    value,
  );

  _is.ColumnValue<int, int> discountCents(int value) => _is.ColumnValue(
    table.discountCents,
    value,
  );

  _is.ColumnValue<String, String> deliveryAddress(String? value) =>
      _is.ColumnValue(
        table.deliveryAddress,
        value,
      );

  _is.ColumnValue<String, String> deliveryAddressLabel(String? value) =>
      _is.ColumnValue(
        table.deliveryAddressLabel,
        value,
      );

  _is.ColumnValue<String, String> deliveryDetails(String? value) =>
      _is.ColumnValue(
        table.deliveryDetails,
        value,
      );

  _is.ColumnValue<String, String> deliveryReference(String? value) =>
      _is.ColumnValue(
        table.deliveryReference,
        value,
      );

  _is.ColumnValue<double, double> deliveryLatitude(double? value) =>
      _is.ColumnValue(
        table.deliveryLatitude,
        value,
      );

  _is.ColumnValue<double, double> deliveryLongitude(double? value) =>
      _is.ColumnValue(
        table.deliveryLongitude,
        value,
      );

  _is.ColumnValue<_inv9o69z.DeliveryFeeStatus, _inv9o69z.DeliveryFeeStatus>
  deliveryFeeStatus(_inv9o69z.DeliveryFeeStatus value) => _is.ColumnValue(
    table.deliveryFeeStatus,
    value,
  );

  _is.ColumnValue<int, int> deliveryFeeCents(int value) => _is.ColumnValue(
    table.deliveryFeeCents,
    value,
  );

  _is.ColumnValue<int, int> deliveryFeeEstimateCents(int? value) =>
      _is.ColumnValue(
        table.deliveryFeeEstimateCents,
        value,
      );

  _is.ColumnValue<int, int> deliveryDistanceMeters(int? value) =>
      _is.ColumnValue(
        table.deliveryDistanceMeters,
        value,
      );

  _is.ColumnValue<String, String> cancelReason(String? value) =>
      _is.ColumnValue(
        table.cancelReason,
        value,
      );

  _is.ColumnValue<String, String> pickupCode(String? value) => _is.ColumnValue(
    table.pickupCode,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> readyForPickupAt(DateTime? value) =>
      _is.ColumnValue(
        table.readyForPickupAt,
        value,
      );

  _is.ColumnValue<String, String> deliveryCode(String? value) =>
      _is.ColumnValue(
        table.deliveryCode,
        value,
      );

  _is.ColumnValue<String, String> deliveredWithoutCodeReason(String? value) =>
      _is.ColumnValue(
        table.deliveredWithoutCodeReason,
        value,
      );

  _is.ColumnValue<int, int> pointsEarned(int? value) => _is.ColumnValue(
    table.pointsEarned,
    value,
  );

  _is.ColumnValue<int, int> rewardDiscountCents(int value) => _is.ColumnValue(
    table.rewardDiscountCents,
    value,
  );

  _is.ColumnValue<String, String> rewardVoucherName(String? value) =>
      _is.ColumnValue(
        table.rewardVoucherName,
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

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> customerId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.customerId,
    value,
  );
}

class OrderTable extends _is.Table<_is.UuidValue?> {
  OrderTable({super.tableRelation}) : super(tableName: 'orders') {
    updateTable = OrderUpdateTable(this);
    number = _is.ColumnInt(
      'number',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    fulfillmentType = _is.ColumnEnum(
      'fulfillmentType',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    totalCents = _is.ColumnInt(
      'totalCents',
      this,
    );
    subtotalCents = _is.ColumnInt(
      'subtotalCents',
      this,
      hasDefault: true,
    );
    discountCents = _is.ColumnInt(
      'discountCents',
      this,
      hasDefault: true,
    );
    deliveryAddress = _is.ColumnString(
      'deliveryAddress',
      this,
    );
    deliveryAddressLabel = _is.ColumnString(
      'deliveryAddressLabel',
      this,
    );
    deliveryDetails = _is.ColumnString(
      'deliveryDetails',
      this,
    );
    deliveryReference = _is.ColumnString(
      'deliveryReference',
      this,
    );
    deliveryLatitude = _is.ColumnDouble(
      'deliveryLatitude',
      this,
    );
    deliveryLongitude = _is.ColumnDouble(
      'deliveryLongitude',
      this,
    );
    deliveryFeeStatus = _is.ColumnEnum(
      'deliveryFeeStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    deliveryFeeCents = _is.ColumnInt(
      'deliveryFeeCents',
      this,
      hasDefault: true,
    );
    deliveryFeeEstimateCents = _is.ColumnInt(
      'deliveryFeeEstimateCents',
      this,
    );
    deliveryDistanceMeters = _is.ColumnInt(
      'deliveryDistanceMeters',
      this,
    );
    cancelReason = _is.ColumnString(
      'cancelReason',
      this,
    );
    pickupCode = _is.ColumnString(
      'pickupCode',
      this,
    );
    readyForPickupAt = _is.ColumnDateTime(
      'readyForPickupAt',
      this,
    );
    deliveryCode = _is.ColumnString(
      'deliveryCode',
      this,
    );
    deliveredWithoutCodeReason = _is.ColumnString(
      'deliveredWithoutCodeReason',
      this,
    );
    pointsEarned = _is.ColumnInt(
      'pointsEarned',
      this,
    );
    rewardDiscountCents = _is.ColumnInt(
      'rewardDiscountCents',
      this,
      hasDefault: true,
    );
    rewardVoucherName = _is.ColumnString(
      'rewardVoucherName',
      this,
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
    customerId = _is.ColumnUuid(
      'customerId',
      this,
    );
  }

  late final OrderUpdateTable updateTable;

  /// El número que se le dice al cliente ("Pedido N.º 1024"): correlativo,
  /// desde 1001. Lo pone el servidor al crear el pedido (nextOrderNumber).
  late final _is.ColumnInt number;

  late final _is.ColumnEnum<_i2b33p21.OrderStatus> status;

  /// A domicilio (por defecto, como todos los pedidos de antes) o recojo en
  /// tienda.
  late final _is.ColumnEnum<_icim3nyh.FulfillmentType> fulfillmentType;

  /// Lo que se cobra, en céntimos: el subtotal menos los descuentos.
  late final _is.ColumnInt totalCents;

  /// A precio normal, sin los regalos (igual al total en los pedidos de
  /// antes de los tipos de promoción).
  late final _is.ColumnInt subtotalCents;

  /// Lo que ahorraron las promociones (subtotal − total).
  late final _is.ColumnInt discountCents;

  /// Solo a domicilio: el servidor la exige ahí; en recojo va null.
  late final _is.ColumnString deliveryAddress;

  /// La copia de la dirección guardada que eligió el cliente (editarla o
  /// borrarla después no cambia el pedido): su nombre ("Casa"), el detalle,
  /// la referencia y la ubicación. Null en los pedidos de antes y en los de
  /// una app que manda la dirección en texto.
  late final _is.ColumnString deliveryAddressLabel;

  late final _is.ColumnString deliveryDetails;

  late final _is.ColumnString deliveryReference;

  late final _is.ColumnDouble deliveryLatitude;

  late final _is.ColumnDouble deliveryLongitude;

  /// El envío acordado (solo a domicilio, con una dirección guardada): en
  /// qué está y el costo vigente (la última propuesta de la tienda; al
  /// aceptarse, el aceptado, que se suma a totalCents; antes, no).
  late final _is.ColumnEnum<_inv9o69z.DeliveryFeeStatus> deliveryFeeStatus;

  late final _is.ColumnInt deliveryFeeCents;

  /// El estimado con la tarifa por km al hacer el pedido (lo que vio el
  /// cliente y la sugerencia del trabajador); null si no hubo.
  late final _is.ColumnInt deliveryFeeEstimateCents;

  /// La distancia de la tienda a la dirección (en línea recta, por el
  /// ajuste por calles), si se conocen las dos ubicaciones.
  late final _is.ColumnInt deliveryDistanceMeters;

  /// Por qué se canceló, si quien lo canceló lo dijo.
  late final _is.ColumnString cancelReason;

  /// Solo en recojo: 6 caracteres sin 0/O/1/I, que el cliente muestra en caja.
  /// Lo genera el servidor; único en toda la tabla.
  late final _is.ColumnString pickupCode;

  /// Cuándo quedó listo para recoger.
  late final _is.ColumnDateTime readyForPickupAt;

  /// Solo a domicilio: como el de recojo, pero lo ve solo el cliente, que se
  /// lo da al repartidor al recibir el pedido. Null en los pedidos de antes
  /// (se entregan sin código).
  late final _is.ColumnString deliveryCode;

  /// Si se entregó sin el código de entrega: por qué (lo escribe quien
  /// administra la tienda, el único que puede hacerlo).
  late final _is.ColumnString deliveredWithoutCodeReason;

  /// Los puntos de recompensas que dio al entregarse (los escribe
  /// OrdersService con lo que devuelve OrderEvents.delivered). Null antes.
  late final _is.ColumnInt pointsEarned;

  /// Lo que descontó el vale de recompensas (va incluido en discountCents).
  late final _is.ColumnInt rewardDiscountCents;

  /// El nombre del vale que usó, como copia para el ticket y el panel.
  late final _is.ColumnString rewardVoucherName;

  late final _is.ColumnDateTime createdAt;

  /// Serverpod no tiene @updatedAt: lo actualiza quien modifica el pedido.
  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnUuid customerId;

  _iqzoui01.UserTable? _customer;

  _iuzd2jqp.OrderItemTable? ___items;

  _is.ManyRelation<_iuzd2jqp.OrderItemTable>? _items;

  _ig0ku1ai.DeliveryFeeOfferTable? ___deliveryFeeOffers;

  _is.ManyRelation<_ig0ku1ai.DeliveryFeeOfferTable>? _deliveryFeeOffers;

  _iqzoui01.UserTable get customer {
    if (_customer != null) return _customer!;
    _customer = _is.createRelationTable(
      relationFieldName: 'customer',
      field: Order.t.customerId,
      foreignField: _iqzoui01.User.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqzoui01.UserTable(tableRelation: foreignTableRelation),
    );
    return _customer!;
  }

  _iuzd2jqp.OrderItemTable get __items {
    if (___items != null) return ___items!;
    ___items = _is.createRelationTable(
      relationFieldName: '__items',
      field: Order.t.id,
      foreignField: _iuzd2jqp.OrderItem.t.orderId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iuzd2jqp.OrderItemTable(tableRelation: foreignTableRelation),
    );
    return ___items!;
  }

  _ig0ku1ai.DeliveryFeeOfferTable get __deliveryFeeOffers {
    if (___deliveryFeeOffers != null) return ___deliveryFeeOffers!;
    ___deliveryFeeOffers = _is.createRelationTable(
      relationFieldName: '__deliveryFeeOffers',
      field: Order.t.id,
      foreignField: _ig0ku1ai.DeliveryFeeOffer.t.orderId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ig0ku1ai.DeliveryFeeOfferTable(tableRelation: foreignTableRelation),
    );
    return ___deliveryFeeOffers!;
  }

  _is.ManyRelation<_iuzd2jqp.OrderItemTable> get items {
    if (_items != null) return _items!;
    var relationTable = _is.createRelationTable(
      relationFieldName: 'items',
      field: Order.t.id,
      foreignField: _iuzd2jqp.OrderItem.t.orderId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iuzd2jqp.OrderItemTable(tableRelation: foreignTableRelation),
    );
    _items = _is.ManyRelation<_iuzd2jqp.OrderItemTable>(
      tableWithRelations: relationTable,
      table: _iuzd2jqp.OrderItemTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _items!;
  }

  _is.ManyRelation<_ig0ku1ai.DeliveryFeeOfferTable> get deliveryFeeOffers {
    if (_deliveryFeeOffers != null) return _deliveryFeeOffers!;
    var relationTable = _is.createRelationTable(
      relationFieldName: 'deliveryFeeOffers',
      field: Order.t.id,
      foreignField: _ig0ku1ai.DeliveryFeeOffer.t.orderId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ig0ku1ai.DeliveryFeeOfferTable(tableRelation: foreignTableRelation),
    );
    _deliveryFeeOffers = _is.ManyRelation<_ig0ku1ai.DeliveryFeeOfferTable>(
      tableWithRelations: relationTable,
      table: _ig0ku1ai.DeliveryFeeOfferTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _deliveryFeeOffers!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    number,
    status,
    fulfillmentType,
    totalCents,
    subtotalCents,
    discountCents,
    deliveryAddress,
    deliveryAddressLabel,
    deliveryDetails,
    deliveryReference,
    deliveryLatitude,
    deliveryLongitude,
    deliveryFeeStatus,
    deliveryFeeCents,
    deliveryFeeEstimateCents,
    deliveryDistanceMeters,
    cancelReason,
    pickupCode,
    readyForPickupAt,
    deliveryCode,
    deliveredWithoutCodeReason,
    pointsEarned,
    rewardDiscountCents,
    rewardVoucherName,
    createdAt,
    updatedAt,
    customerId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'customer') {
      return customer;
    }
    if (relationField == 'items') {
      return __items;
    }
    if (relationField == 'deliveryFeeOffers') {
      return __deliveryFeeOffers;
    }
    return null;
  }
}

class OrderInclude extends _is.IncludeObject {
  OrderInclude._({
    _iqzoui01.UserInclude? customer,
    _iuzd2jqp.OrderItemIncludeList? items,
    _ig0ku1ai.DeliveryFeeOfferIncludeList? deliveryFeeOffers,
  }) {
    _customer = customer;
    _items = items;
    _deliveryFeeOffers = deliveryFeeOffers;
  }

  _iqzoui01.UserInclude? _customer;

  _iuzd2jqp.OrderItemIncludeList? _items;

  _ig0ku1ai.DeliveryFeeOfferIncludeList? _deliveryFeeOffers;

  @override
  Map<String, _is.Include?> get includes => {
    'customer': _customer,
    'items': _items,
    'deliveryFeeOffers': _deliveryFeeOffers,
  };

  @override
  _is.Table<_is.UuidValue?> get table => Order.t;
}

class OrderIncludeList extends _is.IncludeList {
  OrderIncludeList._({
    _is.WhereExpressionBuilder<OrderTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Order.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => Order.t;
}

class OrderRepository {
  const OrderRepository._();

  final attach = const OrderAttachRepository._();

  final attachRow = const OrderAttachRowRepository._();

  /// Returns a list of [Order]s matching the given query parameters.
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
  Future<List<Order>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrderTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    _is.Transaction? transaction,
    OrderInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Order>(
      where: where?.call(Order.t),
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Order] matching the given query parameters.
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
  Future<Order?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrderTable>? where,
    int? offset,
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    _is.Transaction? transaction,
    OrderInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Order>(
      where: where?.call(Order.t),
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Order] by its [id] or null if no such row exists.
  Future<Order?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    OrderInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Order>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Order]s in the list and returns the inserted rows.
  ///
  /// The returned [Order]s will have their `id` fields set.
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
  Future<List<Order>> insert(
    _is.DatabaseSession session,
    List<Order> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Order>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Order] and returns the inserted row.
  ///
  /// The returned [Order] will have its `id` field set.
  Future<Order> insertRow(
    _is.DatabaseSession session,
    Order row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Order>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Order]s in the list and returns the resulting rows.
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
  /// The returned [Order]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Order>> upsert(
    _is.DatabaseSession session,
    List<Order> rows, {
    required _is.ColumnSelections<OrderTable> conflictColumns,
    _is.ColumnSelections<OrderTable>? updateColumns,
    _is.WhereExpressionBuilder<OrderTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Order>(
      rows,
      conflictColumns: conflictColumns(Order.t),
      updateColumns: updateColumns?.call(Order.t),
      updateWhere: updateWhere?.call(Order.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Order] and returns the resulting row.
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
  /// The returned [Order] will have its `id` field set.
  Future<Order?> upsertRow(
    _is.DatabaseSession session,
    Order row, {
    required _is.ColumnSelections<OrderTable> conflictColumns,
    _is.ColumnSelections<OrderTable>? updateColumns,
    _is.WhereExpressionBuilder<OrderTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Order>(
      row,
      conflictColumns: conflictColumns(Order.t),
      updateColumns: updateColumns?.call(Order.t),
      updateWhere: updateWhere?.call(Order.t),
      transaction: transaction,
    );
  }

  /// Updates all [Order]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Order>> update(
    _is.DatabaseSession session,
    List<Order> rows, {
    _is.ColumnSelections<OrderTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Order>(
      rows,
      columns: columns?.call(Order.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Order]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Order> updateRow(
    _is.DatabaseSession session,
    Order row, {
    _is.ColumnSelections<OrderTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Order>(
      row,
      columns: columns?.call(Order.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Order] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Order?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<OrderUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Order>(
      id,
      columnValues: columnValues(Order.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Order]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Order>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OrderUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OrderTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Order>(
      columnValues: columnValues(Order.t.updateTable),
      where: where(Order.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Order]s in the list and returns the deleted rows.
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
  Future<List<Order>> delete(
    _is.DatabaseSession session,
    List<Order> rows, {
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Order>(
      rows,
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Order].
  Future<Order> deleteRow(
    _is.DatabaseSession session,
    Order row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Order>(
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
  Future<List<Order>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrderTable> where,
    _is.OrderByBuilder<OrderTable>? orderBy,
    _is.OrderByListBuilder<OrderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Order>(
      where: where(Order.t),
      orderBy: orderBy?.call(Order.t),
      orderByList: orderByList?.call(Order.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrderTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Order>(
      where: where?.call(Order.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Order] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrderTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Order>(
      where: where(Order.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class OrderAttachRepository {
  const OrderAttachRepository._();

  /// Creates a relation between this [Order] and the given [OrderItem]s
  /// by setting each [OrderItem]'s foreign key `orderId` to refer to this [Order].
  Future<void> items(
    _is.DatabaseSession session,
    Order order,
    List<_iuzd2jqp.OrderItem> orderItem, {
    _is.Transaction? transaction,
  }) async {
    if (orderItem.any((e) => e.id == null)) {
      throw ArgumentError.notNull('orderItem.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $orderItem = orderItem
        .map((e) => e.copyWith(orderId: order.id))
        .toList();
    await session.db.update<_iuzd2jqp.OrderItem>(
      $orderItem,
      columns: [_iuzd2jqp.OrderItem.t.orderId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [Order] and the given [DeliveryFeeOffer]s
  /// by setting each [DeliveryFeeOffer]'s foreign key `orderId` to refer to this [Order].
  Future<void> deliveryFeeOffers(
    _is.DatabaseSession session,
    Order order,
    List<_ig0ku1ai.DeliveryFeeOffer> deliveryFeeOffer, {
    _is.Transaction? transaction,
  }) async {
    if (deliveryFeeOffer.any((e) => e.id == null)) {
      throw ArgumentError.notNull('deliveryFeeOffer.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $deliveryFeeOffer = deliveryFeeOffer
        .map((e) => e.copyWith(orderId: order.id))
        .toList();
    await session.db.update<_ig0ku1ai.DeliveryFeeOffer>(
      $deliveryFeeOffer,
      columns: [_ig0ku1ai.DeliveryFeeOffer.t.orderId],
      transaction: transaction,
    );
  }
}

class OrderAttachRowRepository {
  const OrderAttachRowRepository._();

  /// Creates a relation between the given [Order] and [User]
  /// by setting the [Order]'s foreign key `customerId` to refer to the [User].
  Future<void> customer(
    _is.DatabaseSession session,
    Order order,
    _iqzoui01.User customer, {
    _is.Transaction? transaction,
  }) async {
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }
    if (customer.id == null) {
      throw ArgumentError.notNull('customer.id');
    }

    var $order = order.copyWith(customerId: customer.id);
    await session.db.updateRow<Order>(
      $order,
      columns: [Order.t.customerId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [Order] and the given [OrderItem]
  /// by setting the [OrderItem]'s foreign key `orderId` to refer to this [Order].
  Future<void> items(
    _is.DatabaseSession session,
    Order order,
    _iuzd2jqp.OrderItem orderItem, {
    _is.Transaction? transaction,
  }) async {
    if (orderItem.id == null) {
      throw ArgumentError.notNull('orderItem.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $orderItem = orderItem.copyWith(orderId: order.id);
    await session.db.updateRow<_iuzd2jqp.OrderItem>(
      $orderItem,
      columns: [_iuzd2jqp.OrderItem.t.orderId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [Order] and the given [DeliveryFeeOffer]
  /// by setting the [DeliveryFeeOffer]'s foreign key `orderId` to refer to this [Order].
  Future<void> deliveryFeeOffers(
    _is.DatabaseSession session,
    Order order,
    _ig0ku1ai.DeliveryFeeOffer deliveryFeeOffer, {
    _is.Transaction? transaction,
  }) async {
    if (deliveryFeeOffer.id == null) {
      throw ArgumentError.notNull('deliveryFeeOffer.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $deliveryFeeOffer = deliveryFeeOffer.copyWith(orderId: order.id);
    await session.db.updateRow<_ig0ku1ai.DeliveryFeeOffer>(
      $deliveryFeeOffer,
      columns: [_ig0ku1ai.DeliveryFeeOffer.t.orderId],
      transaction: transaction,
    );
  }
}
