// El modelo Order choca con la clase Order (orderBy) de Serverpod.
import 'package:serverpod/serverpod.dart' hide Order;

import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/pagination.dart';
import '../common/shopper.dart';
import '../common/store_time.dart';
import '../generated/protocol.dart' hide AuditLogRepository;
import '../inventory/inventory_service.dart';
import '../promotions/promotion_engine.dart';
import '../promotions/promotion_pricing.dart';
import 'order_events.dart';
import '../staff/audit_log_repository.dart';
import 'order_number.dart';
import 'order_status_notifier.dart';
import 'pickup_code.dart';
import 'delivery_addresses.dart';
import 'delivery_estimate.dart';
import 'delivery_rates.dart';
import 'states/order_states.dart';
import 'voucher_benefits.dart';
import 'voucher_discount.dart';

/// Una línea del pedido tal como la manda el cliente. Los precios los pone el
/// servidor: [shownUnitPriceCents] es el que mostraba el carrito, y solo se
/// compara (nunca se cobra).
typedef OrderLineInput = ({
  UuidValue productId,
  int quantity,
  int? shownUnitPriceCents,
  int? shownLineTotalCents,
});

/// Un producto que se cobra distinto de lo que mostraba el carrito: por el
/// total de su línea (si el carrito lo mandó) o por el precio unitario
/// (las apps de antes).
typedef PriceChange = ({
  UuidValue productId,
  String name,
  int? shownUnitPriceCents,
  int? unitPriceCents,
  int? shownLineTotalCents,
  int? lineTotalCents,
});

/// El pedido creado, los precios que cambiaron respecto del carrito y los
/// avisos del cobro (p. ej. un regalo sin stock).
typedef PlacedOrder = ({
  Order order,
  List<PriceChange> priceChanges,
  List<String> notices,
});

/// Cómo se cobraría un carrito: las líneas (con el regalo del vale, si lo
/// hay), los productos para mostrarlas, los puntos que daría, los vales del
/// cliente que sirven para ese carrito, el que se aplicó y el estimado del
/// envío a su dirección.
typedef OrderQuote = ({
  PricedCart cart,
  Map<UuidValue, Product> products,
  int pointsEstimate,
  List<VoucherOffer> vouchers,
  AppliedVoucher? voucher,
  DeliveryEstimate delivery,
});

/// En qué va un pedido, para que el cliente filtre los suyos: en curso (ni
/// entregado ni cancelado), entregado (o recogido) o cancelado.
enum OrderProgress { active, delivered, cancelled }

const _finished = {OrderStatus.delivered, OrderStatus.cancelled};

/// Pedidos: los del cliente (crear y ver los suyos) y los del dashboard
/// (listado y cambios de estado). A domicilio o con recojo en tienda: el
/// camino de cada uno lo deciden su flujo y sus estados (`fulfillment/` y
/// `states/`).
class OrdersService {
  OrdersService({
    required this._pricing,
    this._inventory = const InventoryService(),
    this._pickupCode = randomPickupCode,
    this._notifier = const NoOrderStatusNotifier(),
    this._audit = const DbAuditLogRepository(),
    this._events = const NoOrderEvents(),
    this._vouchers = const NoVoucherBenefits(),
    this._addresses = const NoDeliveryAddresses(),
    this._rates = const NoDeliveryRates(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final PromotionPricing _pricing;
  final InventoryService _inventory;
  final PickupCodeGenerator _pickupCode;
  final OrderStatusNotifier _notifier;

  /// La bitácora del equipo: ahí queda un pedido entregado sin su código.
  final AuditLogRepository _audit;

  /// Las recompensas: al entregarse un pedido dan sus puntos, y la
  /// cotización los estima.
  final OrderEvents _events;

  /// Los vales de recompensas: los que sirven para un carrito y usarlos al
  /// pedir.
  final VoucherBenefits _vouchers;

  /// Las direcciones guardadas de los clientes: la que eligió, o su
  /// principal.
  final DeliveryAddresses _addresses;

  /// La tarifa del delivery de la tienda: el estimado del envío.
  final DeliveryRates _rates;
  final DateTime Function() _now;

  /// Cuántos códigos se prueban antes de rendirse: con mil millones
  /// posibles, el segundo ya casi nunca hace falta.
  static const _codeAttempts = 10;

  /// Crea el pedido de [customer] en `pendingConfirmation` y descuenta el
  /// stock, todo en una transacción: si un producto no está disponible o no
  /// alcanza, no se guarda nada.
  ///
  /// A domicilio va a la dirección guardada [addressId] del cliente (sin
  /// ella, a su principal), y el pedido guarda una copia; una app anterior
  /// manda [deliveryAddress] en texto. Sin ninguna, 400 "Agrega una dirección
  /// de entrega". Con recojo en tienda no lleva dirección y se le genera su
  /// código, único en la tabla.
  ///
  /// Con una dirección guardada, el envío queda por calcular (`toQuote`)
  /// con el estimado de la tarifa ([estimateDelivery]) y la distancia, si se
  /// saben; el total todavía no lo suma. Con recojo o con la dirección en
  /// texto, sin envío (`notNeeded`).
  ///
  /// Cobra con las promociones vigentes que [shopper] puede usar
  /// (`PromotionPricing.price`: se acumulan, con regalos a S/ 0). Si el
  /// carrito mostraba otro total de línea (u otro precio unitario, en las
  /// apps de antes), va en `priceChanges`. Las líneas del mismo producto se
  /// juntan. Cada salida, regalos incluidos, queda en el historial de
  /// inventario a nombre del cliente.
  ///
  /// Los productos (los comprados y los de regalo) se bloquean (FOR UPDATE)
  /// al leerlos, en orden por id y
  /// antes de escribir nada: dos pedidos a la vez se ordenan ahí. Si se
  /// bloquearan recién al descontar el stock, cada uno ya tendría la fila
  /// tomada por la clave foránea de sus líneas y se trabarían (deadlock).
  ///
  /// Con [voucherId], el vale de recompensas, después de las promociones:
  /// descuenta del total o agrega su producto gratis como regalo. Se bloquea
  /// después de los productos (el producto gratis va con ellos). Si no
  /// sirve, 400 con el porqué; solo un producto gratis sin stock deja pedir
  /// sin el vale, que sigue disponible (va en `notices`).
  Future<PlacedOrder> create(
    Session session, {
    required User customer,
    required Shopper shopper,
    required FulfillmentType fulfillmentType,
    String? deliveryAddress,
    UuidValue? addressId,
    required List<OrderLineInput> lines,
    UuidValue? voucherId,
  }) async {
    final pickup = fulfillmentType == FulfillmentType.pickup;
    final quantities = <UuidValue, int>{};
    final shownPrices = <UuidValue, int>{};
    final shownLineTotals = <UuidValue, int>{};
    for (final line in lines) {
      quantities.update(
        line.productId,
        (quantity) => quantity + line.quantity,
        ifAbsent: () => line.quantity,
      );
      if (line.shownUnitPriceCents case final shown?) {
        shownPrices.putIfAbsent(line.productId, () => shown);
      }
      if (line.shownLineTotalCents case final shown?) {
        shownLineTotals.putIfAbsent(line.productId, () => shown);
      }
    }
    try {
      return await _create(
        session,
        customer: customer,
        shopper: shopper,
        fulfillmentType: fulfillmentType,
        deliveryAddress: pickup ? null : deliveryAddress,
        addressId: pickup ? null : addressId,
        quantities: quantities,
        shownPrices: shownPrices,
        shownLineTotals: shownLineTotals,
        voucherId: voucherId,
      );
    } on DatabaseUniqueViolationException {
      // Dos pedidos de recojo sacaron el mismo código a la vez: el índice
      // único de pickupCode deja pasar uno solo.
      throw const ApiException.conflict(
        'No se pudo reservar el código de recojo: vuelve a intentarlo',
      );
    }
  }

  Future<PlacedOrder> _create(
    Session session, {
    required User customer,
    required Shopper shopper,
    required FulfillmentType fulfillmentType,
    required String? deliveryAddress,
    required UuidValue? addressId,
    required Map<UuidValue, int> quantities,
    required Map<UuidValue, int> shownPrices,
    required Map<UuidValue, int> shownLineTotals,
    required UuidValue? voucherId,
  }) {
    final productIds = quantities.keys.toList()
      ..sort((a, b) => a.toString().compareTo(b.toString()));

    return session.db.transaction((transaction) async {
      final now = _now().toUtc();
      // El id del pedido va antes que el pedido: el vale lo anota al usarse.
      final orderId = const Uuid().v7obj();
      // A domicilio: la dirección en texto (una app anterior) o la guardada.
      final address =
          fulfillmentType == FulfillmentType.delivery && deliveryAddress == null
          ? await _addresses.find(
                  session,
                  customerId: customer.id!,
                  addressId: addressId,
                  transaction: transaction,
                ) ??
                (throw const ApiException.badRequest(
                  'Agrega una dirección de entrega',
                ))
          : null;
      final giftIds = await _pricing.giftProductIds(
        session,
        productIds.toSet(),
        shopper,
        transaction: transaction,
        customerId: customer.id,
      );
      // El vale, sin bloquear todavía: si regala un producto, ese se bloquea
      // con los demás.
      final voucherOffer = voucherId == null
          ? null
          : (await _vouchers.availableFor(
              session,
              customer.id!,
              transaction: transaction,
            )).where((offer) => offer.id == voucherId).firstOrNull;
      final rewardProductId = voucherOffer?.type == RewardItemType.freeProduct
          ? voucherOffer!.productId
          : null;
      final products = {
        for (final product in await Product.db.find(
          session,
          where: (product) => product.id.inSet(<UuidValue>{
            ...productIds,
            ...giftIds,
            ?rewardProductId,
          }),
          orderBy: (product) => product.id,
          lockMode: LockMode.forUpdate,
          transaction: transaction,
        ))
          product.id!: product,
      };

      // Inexistentes (por id) o dados de baja (por nombre).
      final unavailable = [
        for (final id in productIds)
          if (products[id]?.active != true) products[id]?.name ?? id.toString(),
      ];
      if (unavailable.isNotEmpty) {
        throw ApiException.badRequest(
          'Ya no están disponibles: ${unavailable.join(', ')}',
        );
      }

      final cart = await _pricing.price(
        session,
        [
          for (final id in productIds)
            (
              productId: id,
              name: products[id]!.name,
              listUnitPriceCents: products[id]!.priceCents,
              quantity: quantities[id]!,
            ),
        ],
        shopper,
        transaction: transaction,
        // Los canjes de sus códigos quedan bloqueados hasta el final: dos
        // pedidos a la vez no pasan los usos.
        customerId: customer.id,
        lockCodes: true,
      );
      final bought = {
        for (final line in cart.lines)
          if (!line.isGift) line.productId: line,
      };
      final priceChanges = <PriceChange>[
        for (final id in productIds)
          if (shownLineTotals[id] case final shown?
              when shown != bought[id]!.lineTotalCents)
            (
              productId: id,
              name: products[id]!.name,
              shownUnitPriceCents: null,
              unitPriceCents: null,
              shownLineTotalCents: shown,
              lineTotalCents: bought[id]!.lineTotalCents,
            )
          else if (shownLineTotals[id] == null)
            if (shownPrices[id] case final shown?
                when shown != bought[id]!.unitPriceCents)
              (
                productId: id,
                name: products[id]!.name,
                shownUnitPriceCents: shown,
                unitPriceCents: bought[id]!.unitPriceCents,
                shownLineTotalCents: null,
                lineTotalCents: null,
              ),
      ];

      final notices = [...cart.notices];
      AppliedVoucher? applied;
      if (voucherId != null) {
        if (voucherOffer?.type == RewardItemType.freeProduct) {
          final (voucher, problem) = applyVoucher(
            voucherOffer!,
            cart,
            products,
          );
          if (problem != null) {
            // Sin stock o de baja: se pide sin el vale, que queda disponible.
            notices.add(problem);
          } else {
            await _vouchers.use(
              session,
              voucherId,
              customerId: customer.id!,
              orderId: orderId,
              transaction: transaction,
            );
            applied = voucher;
          }
        } else {
          // Si no estaba disponible, use responde por qué.
          final offer = await _vouchers.use(
            session,
            voucherId,
            customerId: customer.id!,
            orderId: orderId,
            transaction: transaction,
          );
          if (offer.type == RewardItemType.freeProduct) {
            // Se liberó mientras tanto (un pedido cancelado) y su producto
            // no quedó bloqueado con los demás.
            throw const ApiException.conflict(
              'Tu vale cambió: vuelve a intentarlo',
            );
          }
          final (voucher, problem) = applyVoucher(offer, cart, products);
          if (problem != null) throw ApiException.badRequest(problem);
          applied = voucher;
        }
      }
      final rewardDiscount = applied?.discountCents ?? 0;
      final rewardGift = applied?.giftLine;
      final lines = [...cart.lines, ?rewardGift];
      // El envío: solo a domicilio con una dirección guardada.
      final delivery = address == null
          ? null
          : estimateDelivery(
              await _rates.current(session, transaction: transaction),
              latitude: address.latitude,
              longitude: address.longitude,
              productsCents: cart.totalCents - rewardDiscount,
            );

      final order = await Order.db.insertRow(
        session,
        Order(
          id: orderId,
          number: await nextOrderNumber(session, transaction),
          status: OrderStatus.pendingConfirmation,
          fulfillmentType: fulfillmentType,
          totalCents: cart.totalCents - rewardDiscount,
          subtotalCents: cart.subtotalCents,
          discountCents: cart.discountCents + rewardDiscount,
          rewardDiscountCents: rewardDiscount,
          rewardVoucherName: applied?.offer.name,
          deliveryAddress: address?.line ?? deliveryAddress,
          deliveryAddressLabel: address?.label,
          deliveryDetails: address?.details,
          deliveryReference: address?.reference,
          deliveryLatitude: address?.latitude,
          deliveryLongitude: address?.longitude,
          deliveryFeeStatus: delivery == null
              ? DeliveryFeeStatus.notNeeded
              : DeliveryFeeStatus.toQuote,
          deliveryFeeEstimateCents: delivery?.estimateCents,
          deliveryDistanceMeters: delivery?.distanceMeters,
          pickupCode: fulfillmentType == FulfillmentType.pickup
              ? await _freeCode(session, transaction, (o) => o.pickupCode)
              : null,
          deliveryCode: fulfillmentType == FulfillmentType.delivery
              ? await _freeCode(session, transaction, (o) => o.deliveryCode)
              : null,
          createdAt: now,
          updatedAt: now,
          customerId: customer.id!,
        ),
        transaction: transaction,
      );
      await OrderItem.db.insert(session, [
        for (final line in lines)
          OrderItem(
            quantity: line.quantity,
            unitPriceCents: line.unitPriceCents,
            listUnitPriceCents: line.listUnitPriceCents,
            lineTotalCents: line.lineTotalCents,
            isGift: line.isGift,
            fromReward: identical(line, rewardGift),
            promotions: line.promotions,
            orderId: order.id!,
            productId: line.productId,
          ),
      ], transaction: transaction);
      // Un uso de cada código que le ahorró algo.
      if (cart.usedRedemptionIds.isNotEmpty) {
        await OrderPromoCodeUse.db.insert(session, [
          for (final redemptionId in cart.usedRedemptionIds)
            OrderPromoCodeUse(orderId: order.id!, redemptionId: redemptionId),
        ], transaction: transaction);
      }

      // Si un producto no alcanza, inventory responde 409 y la transacción
      // deshace también el pedido. Los regalos ya vienen limitados al stock
      // (el del vale también).
      for (final line in lines) {
        await _inventory.record(
          session,
          (
            productId: line.productId,
            type: MovementType.outgoing,
            quantity: line.quantity,
            reason: 'Pedido ${order.id}',
          ),
          by: customer,
          orderId: order.id,
          transaction: transaction,
        );
      }

      final placed = await Order.db.findById(
        session,
        order.id!,
        include: _customerInclude,
        transaction: transaction,
      );
      return (order: placed!, priceChanges: priceChanges, notices: notices);
    });
  }

  /// Cómo se cobraría el carrito [lines] para [shopper] (con los códigos
  /// que activó [customerId], si tiene cuenta), sin guardar nada, sin tocar
  /// el stock ni gastar usos: lo que muestra el carrito antes de pedir. Los
  /// productos que no existen o están de baja no entran y van en los
  /// avisos. Devuelve también los productos (comprados y de regalo), para
  /// mostrarlos.
  ///
  /// Con cuenta, también sus vales que sirven para el carrito; con
  /// [voucherId], aplica ese (si no sirve, el porqué va en los avisos). Los
  /// puntos se estiman sobre lo que se pagaría, con el vale.
  ///
  /// Con cuenta, también el estimado del envío a la dirección [addressId]
  /// (sin ella, a su principal). Sin cuenta, sin direcciones o con una que
  /// ya no es suya, no se sabe.
  Future<OrderQuote> quote(
    Session session, {
    required Shopper shopper,
    UuidValue? customerId,
    required List<({UuidValue productId, int quantity})> lines,
    UuidValue? voucherId,
    UuidValue? addressId,
  }) async {
    final quantities = <UuidValue, int>{};
    for (final line in lines) {
      quantities.update(
        line.productId,
        (quantity) => quantity + line.quantity,
        ifAbsent: () => line.quantity,
      );
    }
    final found = {
      for (final product in await Product.db.find(
        session,
        where: (product) => product.id.inSet(quantities.keys.toSet()),
      ))
        product.id!: product,
    };
    final notices = [
      for (final id in quantities.keys)
        if (found[id] case final product? when !product.active)
          'Ya no está disponible: ${product.name}'
        else if (found[id] == null)
          'Uno de los productos ya no existe',
    ];
    final available = [
      for (final MapEntry(key: id, value: quantity) in quantities.entries)
        if (found[id] case final product? when product.active)
          (
            productId: id,
            name: product.name,
            listUnitPriceCents: product.priceCents,
            quantity: quantity,
          ),
    ];
    final priced = await _pricing.price(
      session,
      available,
      shopper,
      customerId: customerId,
    );
    final giftIds = {
      for (final line in priced.lines)
        if (line.isGift && !found.containsKey(line.productId)) line.productId,
    };
    final offers = customerId == null
        ? const <VoucherOffer>[]
        : await _vouchers.availableFor(session, customerId);
    final missing = {
      ...giftIds,
      for (final offer in offers)
        if (offer.productId case final id? when !found.containsKey(id)) id,
    };
    final products = {
      ...found,
      if (missing.isNotEmpty)
        for (final product in await Product.db.find(
          session,
          where: (product) => product.id.inSet(missing),
        ))
          product.id!: product,
    };
    final priceNotices = [...notices, ...priced.notices];
    final pricedCart = PricedCart(lines: priced.lines, notices: priceNotices);
    final usable = [
      for (final offer in offers)
        if (applyVoucher(offer, pricedCart, products).$2 == null) offer,
    ];
    AppliedVoucher? applied;
    if (voucherId != null) {
      final offer = offers.where((offer) => offer.id == voucherId).firstOrNull;
      if (offer == null) {
        priceNotices.add('Este vale ya no está disponible');
      } else {
        final (voucher, problem) = applyVoucher(offer, pricedCart, products);
        if (problem != null) priceNotices.add(problem);
        applied = voucher;
      }
    }
    final cart = PricedCart(
      lines: [...priced.lines, ?applied?.giftLine],
      notices: priceNotices,
    );
    final productsCents = cart.totalCents - (applied?.discountCents ?? 0);
    return (
      cart: cart,
      products: products,
      vouchers: usable,
      voucher: applied,
      delivery: await _quoteDelivery(
        session,
        customerId: customerId,
        addressId: addressId,
        productsCents: productsCents,
      ),
      pointsEstimate: await _events.estimatePoints(
        session,
        customerId: customerId,
        lines: [
          for (final line in cart.lines)
            (
              productId: line.productId,
              categoryId: products[line.productId]!.categoryId,
              quantity: line.quantity,
              lineTotalCents: line.lineTotalCents,
              isGift: line.isGift,
            ),
        ],
        totalCents: productsCents,
        placedAt: _now().toUtc(),
      ),
    );
  }

  /// El estimado del envío de la cotización (ver [quote]).
  Future<DeliveryEstimate> _quoteDelivery(
    Session session, {
    required UuidValue? customerId,
    required UuidValue? addressId,
    required int productsCents,
  }) async {
    if (customerId == null) return unknownDeliveryEstimate;
    final DeliveryAddress? address;
    try {
      address = await _addresses.find(
        session,
        customerId: customerId,
        addressId: addressId,
      );
    } on ApiException {
      // Una dirección que ya no existe: la cotización no falla por eso.
      return unknownDeliveryEstimate;
    }
    if (address == null) return unknownDeliveryEstimate;
    return estimateDelivery(
      await _rates.current(session),
      latitude: address.latitude,
      longitude: address.longitude,
      productsCents: productsCents,
    );
  }

  /// Un código (de recojo o de entrega, según [column]) que ningún pedido
  /// tiene todavía en esa columna.
  Future<String> _freeCode(
    Session session,
    Transaction transaction,
    ColumnString Function(OrderTable order) column,
  ) async {
    for (var attempt = 0; attempt < _codeAttempts; attempt++) {
      final code = _pickupCode();
      final taken = await Order.db.count(
        session,
        where: (order) => column(order).equals(code),
        transaction: transaction,
      );
      if (taken == 0) return code;
    }
    throw const ApiException.conflict(
      'No se pudo generar el código del pedido: vuelve a intentarlo',
    );
  }

  /// Los pedidos de [customer], paginados, los más recientes primero. Con
  /// [search], los de ese N.º (si es un número) o con un producto que lo
  /// contiene en el nombre, sin importar mayúsculas; con [progress], los en
  /// curso, los entregados o los cancelados; con [fulfillmentType], los de
  /// ese tipo. [from] y [to] son días de la tienda, ambos incluidos.
  Future<(List<Order>, int)> mine(
    Session session,
    User customer,
    PageQuery page, {
    String? search,
    OrderProgress? progress,
    FulfillmentType? fulfillmentType,
    String? from,
    String? to,
  }) async {
    if (from != null && to != null && from.compareTo(to) > 0) {
      throw const ApiException.badRequest('from no puede ser posterior a to');
    }
    final number = search == null ? null : int.tryParse(search);
    Expression where(OrderTable order) {
      Expression filter = order.customerId.equals(customer.id!);
      filter &= switch (progress) {
        OrderProgress.active => order.status.notInSet(_finished),
        OrderProgress.delivered => order.status.equals(OrderStatus.delivered),
        OrderProgress.cancelled => order.status.equals(OrderStatus.cancelled),
        null => Constant.bool(true),
      };
      if (fulfillmentType != null) {
        filter &= order.fulfillmentType.equals(fulfillmentType);
      }
      if (search != null) {
        final pattern = '%${escapeLike(search)}%';
        Expression matches = order.items.any(
          (item) => item.product.name.ilike(pattern),
        );
        if (number != null) matches |= order.number.equals(number);
        filter &= matches;
      }
      if (from != null) filter &= order.createdAt >= storeDayStart(from);
      if (to != null) {
        filter &= order.createdAt < storeDayStart(addDays(to, 1));
      }
      return filter;
    }

    final orders = await Order.db.find(
      session,
      where: where,
      orderByList: (order) => [order.createdAt.desc(), order.id.desc()],
      limit: page.limit,
      offset: page.offset,
      include: _customerInclude,
    );
    final total = await Order.db.count(session, where: where);
    return (orders, total);
  }

  /// Paginado, los más recientes primero. [from] y [to] son días de la tienda
  /// (hora de Lima), ambos incluidos; cualquiera puede faltar.
  Future<(List<Order>, int)> list(
    Session session,
    PageQuery page, {
    OrderStatus? status,
    FulfillmentType? fulfillmentType,
    String? from,
    String? to,
    int? number,
  }) async {
    if (from != null && to != null && from.compareTo(to) > 0) {
      throw const ApiException.badRequest('from no puede ser posterior a to');
    }
    Expression where(OrderTable order) {
      Expression filter = Constant.bool(true);
      if (status != null) filter &= order.status.equals(status);
      if (fulfillmentType != null) {
        filter &= order.fulfillmentType.equals(fulfillmentType);
      }
      if (from != null) filter &= order.createdAt >= storeDayStart(from);
      if (to != null) {
        filter &= order.createdAt < storeDayStart(addDays(to, 1));
      }
      if (number != null) filter &= order.number.equals(number);
      return filter;
    }

    final orders = await Order.db.find(
      session,
      where: where,
      orderByList: (order) => [order.createdAt.desc(), order.id.desc()],
      limit: page.limit,
      offset: page.offset,
      include: _include,
    );
    final total = await Order.db.count(session, where: where);
    return (orders, total);
  }

  /// Cambia el estado si el flujo del pedido lo permite y el estado actual
  /// deja salir (patrón State con el flujo como Strategy, ver states/ y
  /// fulfillment/): un pedido de recojo o a domicilio se entrega con su
  /// código ([code], el que da el cliente) o, a domicilio, con
  /// [withoutCodeReason] (quien administra la tienda: la ruta lo revisa), que
  /// queda en el pedido y en la bitácora del equipo. El
  /// estado nuevo guarda lo suyo (p. ej. cuándo quedó listo para recoger).
  /// Al cancelar, devuelve al inventario el stock que descontó el pedido, a
  /// nombre de [by]. Todo pasa en una transacción con la fila del pedido
  /// bloqueada: si dos personas lo cambian a la vez, la segunda espera y se
  /// valida contra el estado ya cambiado (así el stock nunca se devuelve dos
  /// veces).
  ///
  /// Al cancelar, [cancelReason] (opcional) queda en el pedido y lo ve el
  /// cliente.
  ///
  /// Ya guardado el cambio, avisa al cliente (ver [OrderStatusNotifier]): sin
  /// esperar, y si el aviso falla, el cambio de estado queda igual.
  Future<Order> changeStatus(
    Session session,
    UuidValue id,
    OrderStatus next, {
    required User by,
    String? code,
    String? withoutCodeReason,
    String? cancelReason,
  }) async {
    final changed = await session.db.transaction((transaction) async {
      final order = await lockOrder(session, id, transaction);
      return changeStatusIn(
        session,
        transaction,
        order,
        next,
        by: by,
        code: code,
        withoutCodeReason: withoutCodeReason,
        cancelReason: cancelReason,
      );
    });
    announceStatus(session, changed);
    return changed;
  }

  /// Avisa que [changed] cambió de estado (el push al cliente y, si se
  /// entregó, sus puntos). Sin esperar: si un aviso falla, queda en el log y
  /// el cambio sigue guardado. Para después de la transacción.
  void announceStatus(Session session, Order changed) {
    try {
      _notifier.statusChanged(changed);
    } on Object catch (error) {
      session.log(
        'No se pudo avisar del pedido ${changed.id}: $error',
        level: LogLevel.warning,
      );
    }
    if (changed.status == OrderStatus.delivered) {
      try {
        _events.announce(changed);
      } on Object catch (error) {
        session.log(
          'No se pudo avisar de los puntos del pedido ${changed.id}: $error',
          level: LogLevel.warning,
        );
      }
    }
  }

  /// El pedido [id] con su fila bloqueada (FOR UPDATE) en [transaction]; 404
  /// si no existe.
  Future<Order> lockOrder(
    Session session,
    UuidValue id,
    Transaction transaction,
  ) async =>
      await Order.db.findById(
        session,
        id,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      ) ??
      (throw const ApiException(404, 'Pedido no encontrado'));

  /// El pedido [id] como lo leen las rutas: con el cliente, las líneas y el
  /// historial del envío.
  Future<Order> reload(
    Session session,
    UuidValue id, {
    Transaction? transaction,
  }) async => (await Order.db.findById(
    session,
    id,
    include: _include,
    transaction: transaction,
  ))!;

  /// El cambio de estado de [changeStatus] sobre [order], ya bloqueada en
  /// [transaction] (p. ej. el envío cancela el pedido que el cliente
  /// rechazó). No avisa: eso es [announceStatus], después de la transacción.
  Future<Order> changeStatusIn(
    Session session,
    Transaction transaction,
    Order order,
    OrderStatus next, {
    required User by,
    String? code,
    String? withoutCodeReason,
    String? cancelReason,
  }) async {
    final id = order.id!;
    final current = orderStateOfOrder(order);
    if (!current.canTransitionTo(next)) {
      throw ApiException.badRequest(current.rejectionReason(next));
    }
    final withoutCode = withoutCodeReason != null;
    if (withoutCode &&
        (order.fulfillmentType != FulfillmentType.delivery ||
            next != OrderStatus.delivered)) {
      throw const ApiException.badRequest(
        'Sin código solo se entrega un pedido a domicilio',
      );
    }
    if (current.exitProblem(
          order,
          next,
          code: code,
          withoutCode: withoutCode,
        )
        case final problem?) {
      throw ApiException.badRequest(problem);
    }

    final now = _now().toUtc();
    final entered =
        orderStateOf(
          next,
          current.flow,
        ).onEnter(
          order.copyWith(
            status: next,
            updatedAt: now,
            deliveredWithoutCodeReason: withoutCode
                ? withoutCodeReason
                : order.deliveredWithoutCodeReason,
            cancelReason: next == OrderStatus.cancelled
                ? cancelReason
                : order.cancelReason,
          ),
          now,
        );
    await Order.db.updateRow(
      session,
      entered,
      columns: (order) => [
        order.status,
        order.updatedAt,
        order.readyForPickupAt,
        order.deliveredWithoutCodeReason,
        order.cancelReason,
      ],
      transaction: transaction,
    );
    if (withoutCode) {
      final customer = await User.db.findById(
        session,
        order.customerId,
        transaction: transaction,
      );
      await _audit.record(
        session,
        action: AuditAction.orderDeliveredWithoutCode,
        actorUserId: by.id,
        targetEmail: customer?.email,
        details: {'order': order.number, 'reason': withoutCodeReason},
        transaction: transaction,
      );
    }
    if (next == OrderStatus.delivered) {
      // Los puntos, en la misma transacción: si algo falla, el pedido no
      // queda entregado sin ellos.
      final points = await _events.delivered(
        session,
        entered,
        await _pointsLines(session, order.id!, transaction),
        transaction,
      );
      await Order.db.updateRow(
        session,
        entered.copyWith(pointsEarned: points),
        columns: (order) => [order.pointsEarned],
        transaction: transaction,
      );
    }
    if (next == OrderStatus.cancelled) {
      await _returnStock(session, order, by, transaction);
      await _events.cancelled(session, entered, transaction);
    }

    return reload(session, id, transaction: transaction);
  }

  /// Pasa a recojo en tienda el pedido a domicilio [order] (ya bloqueada en
  /// [transaction]), cuando el cliente no acepta el envío: con un código de
  /// recojo libre, sin el código de entrega, sin la copia de la dirección y
  /// sin envío. Sigue por confirmar; el total, el vale y los códigos quedan
  /// como estaban.
  Future<Order> switchToPickupIn(
    Session session,
    Transaction transaction,
    Order order,
  ) async {
    try {
      // Si otro pedido toma el mismo código a la vez, el índice único lo
      // impide: todo vuelve atrás y responde 409, como al pedir con recojo.
      final code = await _freeCode(session, transaction, (o) => o.pickupCode);
      await Order.db.updateRow(
        session,
        order.copyWith(
          fulfillmentType: FulfillmentType.pickup,
          pickupCode: code,
          deliveryCode: null,
          deliveryAddress: null,
          deliveryAddressLabel: null,
          deliveryDetails: null,
          deliveryReference: null,
          deliveryLatitude: null,
          deliveryLongitude: null,
          deliveryFeeStatus: DeliveryFeeStatus.notNeeded,
          deliveryFeeCents: 0,
          deliveryFeeEstimateCents: null,
          deliveryDistanceMeters: null,
          updatedAt: _now().toUtc(),
        ),
        transaction: transaction,
      );
    } on DatabaseUniqueViolationException {
      throw const ApiException.conflict(
        'No se pudo reservar el código de recojo: vuelve a intentarlo',
      );
    }
    return reload(session, order.id!, transaction: transaction);
  }

  /// Las líneas de [orderId] como las piden las recompensas, con la
  /// categoría de cada producto.
  Future<List<PointsLine>> _pointsLines(
    Session session,
    UuidValue orderId,
    Transaction transaction,
  ) async => [
    for (final item in await OrderItem.db.find(
      session,
      where: (item) => item.orderId.equals(orderId),
      include: OrderItem.include(product: Product.include()),
      transaction: transaction,
    ))
      (
        productId: item.productId,
        categoryId: item.product!.categoryId,
        quantity: item.quantity,
        lineTotalCents: item.lineTotalCents,
        isGift: item.isGift,
      ),
  ];

  /// Una entrada de inventario por cada línea del pedido. Van por producto en
  /// orden fijo para que dos cancelaciones simultáneas bloqueen las filas en
  /// el mismo orden y no se traben.
  Future<void> _returnStock(
    Session session,
    Order order,
    User by,
    Transaction transaction,
  ) async {
    final items = await OrderItem.db.find(
      session,
      where: (item) => item.orderId.equals(order.id),
      orderBy: (item) => item.productId,
      transaction: transaction,
    );
    for (final item in items) {
      await _inventory.record(
        session,
        (
          productId: item.productId,
          type: MovementType.incoming,
          quantity: item.quantity,
          reason: 'Cancelación del pedido ${order.id}',
        ),
        by: by,
        orderId: order.id,
        transaction: transaction,
      );
    }
  }

  /// Para el cliente: las líneas con su producto.
  static final _customerInclude = Order.include(
    items: OrderItem.includeList(
      orderBy: (item) => item.id,
      include: OrderItem.include(product: Product.include()),
    ),
    deliveryFeeOffers: _offersInclude,
  );

  /// Las propuestas del envío, en orden.
  static final _offersInclude = DeliveryFeeOffer.includeList(
    orderByList: (offer) => [offer.createdAt.asc(), offer.id.asc()],
  );

  /// Para el dashboard: además, quién hizo el pedido.
  static final _include = Order.include(
    customer: User.include(),
    items: OrderItem.includeList(
      orderBy: (item) => item.id,
      include: OrderItem.include(product: Product.include()),
    ),
    deliveryFeeOffers: _offersInclude,
  );
}
