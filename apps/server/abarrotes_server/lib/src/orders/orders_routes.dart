import 'dart:math' as math;

// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../auth/firebase_auth_middleware.dart';
import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/customer_requirements.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../common/money.dart';
import '../common/pagination.dart';
import '../common/shopper.dart';
import '../generated/protocol.dart';
import '../promotions/promotion_engine.dart';
import 'delivery_estimate.dart';
import 'delivery_fee_service.dart';
import 'orders_service.dart';
import 'states/order_states.dart';
import 'voucher_benefits.dart';

/// Rutas de pedidos: crear y ver los propios, para cualquier cuenta; el
/// listado, con `orders.view`, y los cambios de estado, con
/// `orders.updateStatus`. El contacto del cliente solo va con
/// `customers.view`; el código de recojo, para el dueño del pedido y para el
/// personal con `orders.view`, y el de entrega, solo para el dueño.
List<RouteEntry> ordersRoutes(
  OrdersService orders,
  Guards guards, {
  required ShopperResolver shoppers,
}) {
  Route signedIn(Method method, ApiHandler handler) =>
      guards.signedIn(ApiRoute(method, handler));
  Route requires(Permission permission, Method method, ApiHandler handler) =>
      guards.require(permission, ApiRoute(method, handler));
  Map<String, Object?> panelJson(Request request, Order order) =>
      panelOrderJson(request, order);

  return [
    (
      '/orders',
      // El pedido queda a nombre de quien lo crea. Los precios y el total los
      // pone el servidor con los precios de hoy para ese cliente. Cada ítem
      // puede traer el unitPrice que mostraba el carrito: nunca se cobra, solo
      // se compara, y si cambió va en priceChanges. A domicilio (por defecto)
      // lleva la dirección; con recojo en tienda no, y el servidor le genera
      // su código. La cuenta tiene que tener el correo confirmado, el celular
      // y los términos vigentes aceptados (si no, 403 con lo que falta).
      signedIn(Method.post, (session, request) async {
        if (missingToOrder(request.currentUser, request.firebaseIdentity)
            case final missing?) {
          return jsonError(403, missing);
        }
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'fulfillmentType',
            'deliveryAddress',
            'addressId',
            'items',
            'voucherId',
          },
        );
        final fulfillmentType =
            body.oneOf(
              'fulfillmentType',
              FulfillmentType.values,
              required: false,
            ) ??
            FulfillmentType.delivery;
        final deliveryAddress = body.text(
          'deliveryAddress',
          maxLength: 255,
          required: false,
        );
        // A domicilio, la dirección guardada (sin addressId, la principal);
        // una app anterior manda deliveryAddress en texto. Con recojo,
        // addressId se ignora.
        final addressId = body.uuid('addressId', required: false);
        switch (fulfillmentType) {
          case FulfillmentType.pickup when body.has('deliveryAddress'):
            body.reject(
              'deliveryAddress no va en un pedido de recojo en tienda',
            );
          default:
        }
        final items = body.objects(
          'items',
          allowed: const {'productId', 'quantity', 'unitPrice', 'lineTotal'},
          min: 1,
          max: 100,
        );
        final lines = [
          for (final item in items ?? const <InputReader>[])
            (
              productId: item.uuid('productId'),
              quantity: item.integer('quantity', min: 1, max: 999),
              shownUnitPrice: item.cents(
                'unitPrice',
                minCents: 0,
                required: false,
              ),
              shownLineTotal: item.cents(
                'lineTotal',
                minCents: 0,
                required: false,
              ),
            ),
        ];
        // Un vale de recompensas del cliente (opcional).
        final voucherId = body.uuid('voucherId', required: false);
        body.check();

        final placed = await orders.create(
          session,
          customer: request.currentUser,
          shopper: await shoppers.resolve(session, request.firebaseIdentity),
          fulfillmentType: fulfillmentType,
          deliveryAddress: deliveryAddress,
          addressId: addressId,
          lines: [
            for (final line in lines)
              (
                productId: line.productId!,
                quantity: line.quantity!,
                shownUnitPriceCents: line.shownUnitPrice,
                shownLineTotalCents: line.shownLineTotal,
              ),
          ],
          voucherId: voucherId,
        );
        return jsonResponse(201, {
          ...orderJson(placed.order, withCodes: true),
          'priceChanges': placed.priceChanges.map(priceChangeJson).toList(),
          'notices': placed.notices,
        });
      }),
    ),
    (
      '/orders/quote',
      // Pública: sin token (o con uno que no sirve), con las promociones de
      // todos. Cómo se cobraría el carrito, sin guardar nada. Con cuenta,
      // también sus vales que sirven (`vouchers`) y, con voucherId, el
      // aplicado (`voucher`; si no sirve, el porqué va en `notices`).
      ApiRoute(Method.post, (session, request) async {
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {'items', 'voucherId', 'addressId'},
        );
        final items = body.objects(
          'items',
          allowed: const {'productId', 'quantity'},
          min: 1,
          max: 100,
        );
        final lines = [
          for (final item in items ?? const <InputReader>[])
            (
              productId: item.uuid('productId'),
              quantity: item.integer('quantity', min: 1, max: 999),
            ),
        ];
        final voucherId = body.uuid('voucherId', required: false);
        final addressId = body.uuid('addressId', required: false);
        body.check();

        final identity = await optionalIdentity(guards.verifier, request);
        // Con cuenta, también las promociones de los códigos que activó.
        final customer = identity == null
            ? null
            : await User.db.findFirstRow(
                session,
                where: (user) => user.firebaseUid.equals(identity.uid),
              );
        final (
          :cart,
          :products,
          :pointsEstimate,
          :vouchers,
          :voucher,
          :delivery,
        ) = await orders.quote(
          session,
          shopper: await shoppers.resolve(session, identity),
          customerId: customer?.id,
          lines: [
            for (final line in lines)
              (productId: line.productId!, quantity: line.quantity!),
          ],
          voucherId: customer == null ? null : voucherId,
          addressId: customer == null ? null : addressId,
        );
        final rewardDiscount = voucher?.discountCents ?? 0;
        return jsonResponse(200, {
          'lines': [
            for (final line in cart.lines)
              pricedLineJson(
                line,
                products[line.productId]!,
                fromReward: identical(line, voucher?.giftLine),
              ),
          ],
          'subtotal': formatMoney(cart.subtotalCents),
          // Con lo que descuenta el vale (también en rewardDiscount).
          'discount': formatMoney(cart.discountCents + rewardDiscount),
          'total': formatMoney(cart.totalCents - rewardDiscount),
          'rewardDiscount': formatMoney(rewardDiscount),
          'vouchers': [for (final offer in vouchers) voucherOfferJson(offer)],
          'voucher': voucher == null
              ? null
              : {
                  'id': voucher.offer.id.toString(),
                  'name': voucher.offer.name,
                  'discount': formatMoney(voucher.discountCents),
                },
          'notices': cart.notices,
          // Los puntos de recompensas que daría al entregarse (0 sin cuenta).
          'pointsEstimate': pointsEstimate,
          // El envío a la dirección (addressId o la principal): no va en el
          // total.
          'delivery': deliveryEstimateJson(delivery),
        });
      }),
    ),
    (
      '/orders/mine',
      // Filtros: search (el N.º o un producto del pedido), state (active,
      // delivered o cancelled), fulfillmentType, y from y to (días de la
      // tienda).
      signedIn(Method.get, (session, request) async {
        final query = InputReader.query(
          request,
          allowed: {
            ...PageQuery.fields,
            'search',
            'state',
            'fulfillmentType',
            'from',
            'to',
          },
        );
        final page = PageQuery.read(query);
        final search = query.text('search', maxLength: 100, required: false);
        final progress = query.oneOf(
          'state',
          OrderProgress.values,
          required: false,
        );
        final fulfillmentType = query.oneOf(
          'fulfillmentType',
          FulfillmentType.values,
          required: false,
        );
        final from = query.day('from', required: false);
        final to = query.day('to', required: false);
        query.check();

        final (list, total) = await orders.mine(
          session,
          request.currentUser,
          page,
          search: search,
          progress: progress,
          fulfillmentType: fulfillmentType,
          from: from,
          to: to,
        );
        return jsonResponse(
          200,
          page.wrap(
            [for (final order in list) orderJson(order, withCodes: true)],
            total,
          ),
        );
      }),
    ),
    (
      '/orders',
      requires(Permission.ordersView, Method.get, (session, request) async {
        final query = InputReader.query(
          request,
          allowed: {
            ...PageQuery.fields,
            'status',
            'fulfillmentType',
            'from',
            'to',
            'number',
          },
        );
        final page = PageQuery.read(query);
        final status = query.oneOf(
          'status',
          OrderStatus.values,
          required: false,
        );
        final fulfillmentType = query.oneOf(
          'fulfillmentType',
          FulfillmentType.values,
          required: false,
        );
        final from = query.day('from', required: false);
        final to = query.day('to', required: false);
        final number = query.integer('number', required: false);
        query.check();

        final (list, total) = await orders.list(
          session,
          page,
          status: status,
          fulfillmentType: fulfillmentType,
          from: from,
          to: to,
          number: number,
        );
        return jsonResponse(
          200,
          page.wrap(
            list.map((order) => panelJson(request, order)).toList(),
            total,
          ),
        );
      }),
    ),
    (
      '/orders/:id/status',
      requires(Permission.ordersUpdateStatus, Method.patch, (
        session,
        request,
      ) async {
        final id = idParam(request);
        // pickupCode: el que muestra el cliente al recoger su pedido.
        // deliveryCode: el que el cliente le da al repartidor.
        // withoutCodeReason: entregar a domicilio sin el código (solo con
        // staff.manage), por qué; queda en el pedido y en la bitácora.
        final body = InputReader.body(
          await readJsonBody(request),
          allowed: const {
            'status',
            'pickupCode',
            'deliveryCode',
            'withoutCodeReason',
            'cancelReason',
          },
        );
        final status = body.oneOf('status', OrderStatus.values);
        final pickupCode = body.text(
          'pickupCode',
          maxLength: 20,
          required: false,
        );
        final deliveryCode = body.text(
          'deliveryCode',
          maxLength: 20,
          required: false,
        );
        final withoutCodeReason = body.text(
          'withoutCodeReason',
          maxLength: 255,
          required: false,
        );
        if (withoutCodeReason != null && withoutCodeReason.length < 5) {
          body.reject('Escribe por qué se entrega sin código');
        }
        // cancelReason: al cancelar, por qué (opcional); lo ve el cliente.
        final cancelReason = body.text(
          'cancelReason',
          maxLength: 200,
          required: false,
        );
        if (cancelReason != null) {
          if (cancelReason.length < 5) {
            body.reject('cancelReason debe tener al menos 5 caracteres');
          } else if (status != null && status != OrderStatus.cancelled) {
            body.reject('cancelReason va solo al cancelar');
          }
        }
        body.check();
        if (withoutCodeReason != null &&
            !request.staffAccess.can(Permission.staffManage)) {
          return jsonError(
            403,
            'Solo quien administra la tienda entrega un pedido sin código',
          );
        }

        final order = await orders.changeStatus(
          session,
          id,
          status!,
          by: request.currentUser,
          code: pickupCode ?? deliveryCode,
          withoutCodeReason: withoutCodeReason,
          cancelReason: cancelReason,
        );
        return jsonResponse(200, panelJson(request, order));
      }),
    ),
  ];
}

/// El pedido con sus líneas, como lo lee la app (`Order.fromJson`). Montos
/// como texto ("4.5") y estado como en el modelo (`pendingConfirmation`,
/// `confirmed`…). `allowedNextStatuses` sale del flujo de su tipo de
/// entrega: las apps arman sus botones con eso, sin las transiciones escritas
/// a mano. Los códigos de recojo y de entrega, solo con [withCodes] (el dueño
/// del pedido); el de recojo, además con [withPickupCode] (el personal con
/// `orders.view`). El de entrega nunca va al personal: se lo pide al
/// cliente.
Map<String, Object?> orderJson(
  Order order, {
  bool withCodes = false,
  bool withPickupCode = false,
}) {
  final offers = order.deliveryFeeOffers ?? const <DeliveryFeeOffer>[];
  return {
    'id': order.id.toString(),
    'number': order.number,
    'status': order.status.name,
    'fulfillmentType': order.fulfillmentType.name,
    'allowedNextStatuses': [
      for (final status in orderStateOfOrder(order).nextStatuses) status.name,
    ],
    // A precio normal, lo que ahorraron las promociones (y el vale) y lo
    // cobrado.
    'subtotal': formatMoney(order.subtotalCents),
    'discount': formatMoney(order.discountCents),
    'total': formatMoney(order.totalCents),
    // El vale de recompensas: lo que descontó (va incluido en discount) y
    // su nombre.
    'rewardDiscount': formatMoney(order.rewardDiscountCents),
    'rewardVoucherName': order.rewardVoucherName,
    'deliveryAddress': order.deliveryAddress,
    // La copia de la dirección guardada: su nombre, el detalle y la
    // referencia (null en los pedidos de antes o con la dirección en texto).
    'deliveryAddressLabel': order.deliveryAddressLabel,
    'deliveryDetails': order.deliveryDetails,
    'deliveryReference': order.deliveryReference,
    // El envío acordado: en qué está, el costo vigente (la última propuesta
    // de la tienda; el aceptado, ya sumado al total), el estimado que vio el
    // cliente, el historial y cuántas contrapropuestas le quedan.
    'deliveryFeeStatus': order.deliveryFeeStatus.name,
    'deliveryFee': formatMoney(order.deliveryFeeCents),
    'deliveryFeeEstimate': switch (order.deliveryFeeEstimateCents) {
      final cents? => formatMoney(cents),
      null => null,
    },
    'deliveryFeeOffers': [
      for (final offer in offers)
        {
          'id': offer.id.toString(),
          'fromCustomer': offer.fromCustomer,
          'amount': formatMoney(offer.amountCents),
          'comment': offer.comment,
          'createdAt': offer.createdAt.toUtc().toIso8601String(),
        },
    ],
    'counterOffersLeft': math.max(
      0,
      DeliveryFeeService.maxCounters -
          offers.where((offer) => offer.fromCustomer).length,
    ),
    // Por qué se canceló, si quien lo canceló lo dijo.
    'cancelReason': order.cancelReason,
    'pickupCode': withCodes || withPickupCode ? order.pickupCode : null,
    'deliveryCode': withCodes ? order.deliveryCode : null,
    // Para todos: si entregarlo pide el código (los pedidos de antes no lo
    // tienen), así el panel sabe si pedírselo al cliente.
    'hasDeliveryCode': order.deliveryCode != null,
    'deliveredWithoutCodeReason': order.deliveredWithoutCodeReason,
    // Los puntos de recompensas que dio al entregarse (null antes).
    'pointsEarned': order.pointsEarned,
    'readyForPickupAt': order.readyForPickupAt?.toUtc().toIso8601String(),
    'createdAt': order.createdAt.toUtc().toIso8601String(),
    'updatedAt': order.updatedAt.toUtc().toIso8601String(),
    'customerId': order.customerId.toString(),
    'items': [
      for (final item in order.items ?? const <OrderItem>[])
        {
          'id': item.id.toString(),
          'quantity': item.quantity,
          'listUnitPrice': formatMoney(item.listUnitPriceCents),
          'unitPrice': formatMoney(item.unitPriceCents),
          'lineTotal': formatMoney(item.lineTotalCents),
          'isGift': item.isGift,
          // Un regalo que puso un vale de producto gratis.
          'fromReward': item.fromReward,
          'promotions': [
            for (final applied in item.promotions ?? const <AppliedPromotion>[])
              {
                'label': applied.label,
                'saved': formatMoney(applied.savedCents),
              },
          ],
          'orderId': item.orderId.toString(),
          'productId': item.productId.toString(),
          'product': {
            'id': item.product!.id.toString(),
            'name': item.product!.name,
            'imageUrl': item.product!.imageUrl,
          },
        },
    ],
  };
}

/// Una línea cotizada, como las del pedido (sin ids de pedido ni de línea).
/// [fromReward]: el regalo de un vale de producto gratis.
Map<String, Object?> pricedLineJson(
  PricedLine line,
  Product product, {
  bool fromReward = false,
}) => {
  'productId': line.productId.toString(),
  'product': {
    'id': product.id.toString(),
    'name': product.name,
    'imageUrl': product.imageUrl,
  },
  'quantity': line.quantity,
  'listUnitPrice': formatMoney(line.listUnitPriceCents),
  'unitPrice': formatMoney(line.unitPriceCents),
  'lineTotal': formatMoney(line.lineTotalCents),
  'isGift': line.isGift,
  'fromReward': fromReward,
  'promotions': [
    for (final applied in line.promotions)
      {'label': applied.label, 'saved': formatMoney(applied.savedCents)},
  ],
};

/// Un vale que el cliente puede usar en el carrito, como lo lee la app
/// (`VoucherOffer`). Los montos, como texto.
Map<String, Object?> voucherOfferJson(VoucherOffer offer) => {
  'id': offer.id.toString(),
  'name': offer.name,
  'type': offer.type.name,
  'amount': offer.amountCents == null ? null : formatMoney(offer.amountCents!),
  'percent': offer.percent,
  'maxDiscount': offer.maxDiscountCents == null
      ? null
      : formatMoney(offer.maxDiscountCents!),
  'minPurchase': offer.minPurchaseCents == null
      ? null
      : formatMoney(offer.minPurchaseCents!),
  'productId': offer.productId?.toString(),
  'quantity': offer.quantity,
  'expiresAt': offer.expiresAt.toUtc().toIso8601String(),
};

/// Un precio que cambió entre el carrito y el cobro, para avisarle al
/// cliente: el total de la línea o, si el carrito mandó el precio
/// unitario (apps de antes), ese.
Map<String, Object?> priceChangeJson(PriceChange change) => {
  'productId': change.productId.toString(),
  'name': change.name,
  if (change.shownLineTotalCents case final shown?) ...{
    'shownLineTotal': formatMoney(shown),
    'lineTotal': formatMoney(change.lineTotalCents!),
  } else ...{
    'shownUnitPrice': formatMoney(change.shownUnitPriceCents!),
    'unitPrice': formatMoney(change.unitPriceCents!),
  },
};

/// Como [orderJson] y, para el panel, quién lo hizo: sus datos de contacto
/// solo [withCustomer] (`customers.view`); si no, `customer` va en null.
/// El pedido como lo lee el panel, según los permisos de quien pide: los
/// datos del cliente con `customers.view` y el código de recojo con
/// `orders.view`.
Map<String, Object?> panelOrderJson(Request request, Order order) =>
    adminOrderJson(
      order,
      withCustomer: request.staffAccess.can(Permission.customersView),
      withPickupCode: request.staffAccess.can(Permission.ordersView),
    );

Map<String, Object?> adminOrderJson(
  Order order, {
  required bool withCustomer,
  required bool withPickupCode,
}) {
  final customer = order.customer!;
  return {
    ...orderJson(order, withPickupCode: withPickupCode),
    // Para el repartidor: dónde está la dirección, si el cliente guardó su
    // ubicación.
    'deliveryLocation': switch ((
      order.deliveryLatitude,
      order.deliveryLongitude,
    )) {
      (final latitude?, final longitude?) => {
        'latitude': latitude,
        'longitude': longitude,
      },
      _ => null,
    },
    // Lo que calculó la tarifa al pedir, en km con un decimal.
    'deliveryDistanceKm': switch (order.deliveryDistanceMeters) {
      final meters? => (meters / 100).round() / 10,
      null => null,
    },
    'customer': withCustomer
        ? {
            'id': customer.id.toString(),
            'name': customer.name,
            'email': customer.email,
            'phone': customer.phone,
            // Para confirmar quién recibe o recoge el pedido.
            'dni': customer.dni,
          }
        : null,
  };
}

/// El estimado del envío como lo lee la app: el monto en texto y la
/// distancia en km con un decimal; null lo que no se sabe.
Map<String, Object?> deliveryEstimateJson(DeliveryEstimate estimate) => {
  'estimate': switch (estimate.estimateCents) {
    final cents? => formatMoney(cents),
    null => null,
  },
  'distanceKm': switch (estimate.distanceMeters) {
    final meters? => (meters / 100).round() / 10,
    null => null,
  },
  'outsideZone': estimate.outsideZone,
};
