import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../common/page_list.dart';
import '../config/api_config.dart';
import '../session/session.dart';
import '../session/session_provider.dart';
import 'http_order_repository.dart';
import 'order.dart';
import 'order_filter.dart';
import 'order_repository.dart';

/// Los pedidos desde el servidor. Los tests lo reemplazan por uno en memoria.
final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => HttpOrderRepository(ref.watch(apiClientProvider)),
);

/// El último pedido hecho desde el carrito, para el aviso de "Mis pedidos":
/// el total que cobró la tienda y los precios que cambiaron.
final placedOrderProvider = NotifierProvider<PlacedOrderNotifier, Order?>(
  PlacedOrderNotifier.new,
);

class PlacedOrderNotifier extends Notifier<Order?> {
  @override
  Order? build() => null;

  void set(Order order) => state = order;
}

/// Los pedidos de la cuenta abierta, página a página, con su búsqueda y
/// sus filtros. Se vuelve a cargar si cambia la cuenta. Desde aquí el
/// cliente responde el envío de un pedido.
final myOrdersProvider = AsyncNotifierProvider.autoDispose
    .family<MyOrdersNotifier, PageList<Order>, MyOrdersFilter>(
      MyOrdersNotifier.new,
    );

class MyOrdersNotifier extends AsyncNotifier<PageList<Order>> {
  MyOrdersNotifier(this.filter);

  final MyOrdersFilter filter;
  int _page = 1;

  @override
  Future<PageList<Order>> build() {
    _page = 1;
    // Sin cuenta todavía (la sesión carga) espera: cuando la sesión cambie,
    // este provider se reconstruye. /mis-pedidos sin cuenta ni llega aquí:
    // el guard manda al ingreso.
    if (ref.watch(sessionProvider) is! SignedIn) {
      return Completer<PageList<Order>>().future;
    }
    return _fetch(1);
  }

  /// Vuelve a pedir la primera página sin pasar por "cargando": la lista
  /// sigue en pantalla y cada pedido se actualiza en su lugar (el
  /// seguimiento anima el avance del estado).
  Future<void> refresh() async {
    final fresh = await _fetch(1);
    _page = 1;
    state = AsyncData(fresh);
  }

  /// Agrega la página siguiente al final. Si falla, la lista queda como
  /// estaba y el error sale de aquí.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.withLoadingMore());
    try {
      final next = await _fetch(_page + 1);
      _page++;
      state = AsyncData(current.append(next));
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }

  /// Acepta la última propuesta de envío de la tienda.
  Future<void> acceptDeliveryFee(Order order) => _respond(
    order,
    (repository, token) => repository.acceptDeliveryFee(
      token,
      order.id,
      offerId: order.lastStoreOffer!.id,
    ),
  );

  /// Propone [amountCents] (menos que la propuesta de la tienda), con un
  /// comentario opcional.
  Future<void> counterDeliveryFee(
    Order order, {
    required int amountCents,
    String? comment,
  }) => _respond(
    order,
    (repository, token) => repository.counterDeliveryFee(
      token,
      order.id,
      offerId: order.lastStoreOffer!.id,
      amountCents: amountCents,
      comment: comment,
    ),
  );

  /// No acepta el envío: el pedido se cancela o pasa a recojo.
  Future<void> rejectDeliveryFee(Order order, DeliveryFeeRejection then) =>
      _respond(
        order,
        (repository, token) => repository.rejectDeliveryFee(
          token,
          order.id,
          offerId: order.lastOffer!.id,
          then: then,
        ),
      );

  /// Manda la respuesta y pone el pedido como quedó en su lugar de la
  /// lista. Si falla, la lista queda como estaba y el error sale de aquí.
  Future<void> _respond(
    Order order,
    Future<Order> Function(OrderRepository repository, String token) send,
  ) async {
    final token = await ref.read(authRepositoryProvider).idToken();
    final updated = await send(ref.read(orderRepositoryProvider), token);
    if (state.value case final current?) {
      state = AsyncData(current.replace(updated, (o) => o.id == updated.id));
    }
  }

  Future<PageList<Order>> _fetch(int page) async {
    final token = await ref.read(authRepositoryProvider).idToken();
    return ref
        .read(orderRepositoryProvider)
        .mine(token, page: page, filter: filter);
  }
}
